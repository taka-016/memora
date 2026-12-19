import assert from 'node:assert/strict';
import {fixture, stamped, commit, expectCommit, remove, root, token, write} from './firestore_rules_fixture.mjs';

const availability = 'app_settings/availability';
const group = 'shared-rules-group';
const trip = 'trip_entries/shared-rules-trip';
const uid = 'verified-user-without-permissions';

async function get(path, bearer) {
  const headers = bearer ? {Authorization: `Bearer ${bearer}`} : {};
  return (await fetch(`${root}/${path}`, {headers})).status;
}

await expectCommit('owner', [
  write(availability, {minimumBuildNumber: 0}),
  write(`groups/${group}`, {ownerId: 'another-member', version: 1}),
], 200, '公開設定と別アカウントのグループを準備');
const joined = token(uid, true, {groupIds:[group]});
const record = version => write(trip, {groupId:group, version});
await expectCommit(uid,[record(1)],403,'未所属の記録を作成できない');
await expectCommit(joined,[record(1)],200,'一般メンバーが記録を作成できる');
assert.equal(await get(trip, joined),200);
assert.equal(await get('trip_entries', joined),403);
for (const bearer of [null, token(uid), token(uid,false,{groupIds:[group]})]) {
  assert.equal(await get(trip,bearer),403);
  await expectCommit(bearer,[record(2)],403,'未所属・未確認では編集できない');
  await expectCommit(bearer,[remove(trip)],403,'未所属・未確認では削除できない');
}
assert.equal(await get(availability),200);
await expectCommit(joined,[write(availability,{})],403,'利用可否は変更不可');
await expectCommit(joined,[record(2)],200,'共同編集');
await expectCommit(joined,[remove(trip)],200,'共同削除');

const f = await fixture('access');
const member = 'members/'+f.invitee;
const data = {accountId:null,ownerId:f.member,version:1};
const invitation = code => stamped('member_invitations/'+code,{
  invitationCode:code, inviteeId:f.invitee, inviterId:f.member, version:1,
});
const registration = 'member_account_registrations/'+uid;
const accept = code => [
  stamped(registration,{memberId:f.invitee, invitationCode:code}),
  write(member,{...data,accountId:uid,version:2}),
  remove('member_invitations/'+code),
];
await expectCommit(joined,[invitation('old')],403,'第三者は発行できない');
await expectCommit(f.uid,[invitation('old')],200,'所有者の発行');
await expectCommit(f.uid,[remove('member_invitations/old'),invitation('new')],200,'再発行');
assert.equal(await get('member_invitations/new',token(uid)),200);
assert.equal(await get('member_invitations',token(uid)),403);
assert.equal(await get(member,joined),403);
await expectCommit('owner',[write('member_invitations/expired',{version:1,inviteeId:f.invitee,invitationCode:'expired',createdAt:{__value:{timestampValue:'2020-01-01T00:00:00Z'}}})],200,'期限切れを準備');
await expectCommit(uid,accept('expired'),403,'期限切れ');
await expectCommit(uid,accept('old'),403,'旧コード');
await expectCommit(uid,accept('new').slice(1),403,'登録なし');
await expectCommit(uid,accept('new').slice(0,2),403,'招待削除なし');
await expectCommit(uid,accept('new'),200,'招待受理');
await expectCommit(uid,[remove(registration)],403,'登録単独削除');
await expectCommit(f.uid,[invitation('again')],403,'紐づけ後は発行不可');
const admin = token(uid,true,{memberId:f.invitee,groupIds:[f.group]});
const path = 'group_members/'+f.group+':'+f.invitee;
const link = isAdministrator => write(path,{groupId:f.group,memberId:f.invitee,isAdministrator});
await expectCommit(admin,[link(true)],403,'自己追加');
await expectCommit(f.uid,[link(false)],200,'所有者が追加');
await expectCommit(admin,[link(true)],403,'自己昇格');
await expectCommit(f.uid,[link(true)],200,'所有者が昇格');
await expectCommit(admin,[remove('group_members/'+f.group+':'+f.member)],403,'所有者を除外できない');
const existingLink = {groupId:f.group,memberId:f.member,isAdministrator:false};
const ownerLink = 'group_members/'+f.group+':'+f.member;
await expectCommit(admin,[write(ownerLink,{...existingLink,color:'#123456',orderIndex:2})],200,'管理者は所属色と順番を編集できる');
for (const field of ['displayName','birthday','gender']) {
  await expectCommit(admin,[write(ownerLink,{...existingLink,[field]:'変更'})],403,'管理者は他人の表示項目を変更できない');
}
await expectCommit(admin,[write('groups/'+f.group,{ownerId:f.member,version:2})],200,'管理者の編集');
await expectCommit(admin,[remove(path)],200,'管理者が除外');
await expectCommit(f.uid,[write(member,{...data,accountId:uid,version:3,groupCount:1})],403,'所属数変更不可');
await expectCommit(f.uid,[remove(member),remove(registration)],403,'登録解除を伴っても退避は必須');
await expectCommit(f.uid,[
  write('deleted_members/'+f.invitee,{...data,accountId:uid,version:2}),
  remove(member),remove(registration),
],200,'所有者による退避と登録解除の同時確定');

for (const types of [['new','new'],['new','invite'],['invite','invite']]) {
  const accountId = types.join('-');
  const batches = [];
  for (const [i,type] of types.entries()) {
    const memberId = accountId+i;
    const code = type==='invite'?memberId:undefined;
    if (code) await expectCommit('owner',[
      write('members/'+memberId,{...data,groupCount:0}),
      stamped('member_invitations/'+code,{invitationCode:code,inviteeId:memberId,version:1}),
    ],200,'招待を準備');
    batches.push([
      stamped('member_account_registrations/'+accountId,{memberId,invitationCode:code}),
      write('members/'+memberId,{accountId,ownerId:code?f.member:null,groupCount:0,version:code?2:1}),
      ...(code?[remove('member_invitations/'+code)]:[]),
    ]);
  }
  const results = await Promise.all(batches.map(batch=>commit(accountId,batch)));
  assert.equal(results.filter(([status])=>status===200).length,1,JSON.stringify(results));
  for (const batch of batches) await expectCommit(accountId,batch,403,'登録の再利用不可');
}

const calendar = (groupId,version) => write('calendar_events/move',{
  groupId,version,labelType:'group',memberId:null,labelId:null,
});
await expectCommit(joined,[calendar(group,1)],200,'予定作成');
await expectCommit(joined,[calendar('outside',2)],403,'未所属へ移動不可');
await expectCommit(token(uid,true,{groupIds:['outside']}),[calendar('outside',2)],403,'未所属から移動不可');
await expectCommit(token(uid,true,{groupIds:[group,'outside']}),[calendar('outside',2)],200,'所属間で移動');

assert.equal(await get('member_events/new-event',joined),404,'メンバー別イベントの新規作成前に未登録を確認できる');
assert.equal(await get('calendar_event_overrides/new-override',joined),404,'予定の個別回の未登録を確認できる');

async function query(collectionId,fieldPath,stringValue,bearer) {
  const response = await fetch(root+':runQuery',{
    method:'POST', headers:{Authorization:'Bearer '+bearer,'Content-Type':'application/json'},
    body:JSON.stringify({structuredQuery:{
      from:[{collectionId}],where:{fieldFilter:{field:{fieldPath},op:'EQUAL',value:{stringValue}}},
    }}),
  });
  assert.equal(response.status,200,await response.text());
}
await query('members','accountId','access-uid',token('access-uid'));
await query('members','ownerId',f.member,f.uid);
await query('group_members','memberId',f.member,token('access-uid'));
await query('group_members','groupId',f.group,f.uid);
await query('trip_entries','groupId',group,joined);

await expectCommit('owner',[
  write('deleted_groups/archived',{ownerId:'old'}),
  write('deleted_members/archived',{ownerId:'old'}),
],200,'退避済みのグループとメンバー');
await expectCommit(f.uid,[
  write('groups/archived',{ownerId:f.member,version:1}),
  write('group_members/archived:'+f.member,{memberId:f.member,groupId:'archived'}),
],403,'退避済みグループIDで過去の記録にアクセスできない');
await expectCommit(f.uid,[
  write('members/archived',{ownerId:f.member,version:1,accountId:null,groupCount:0}),
],403,'退避済みメンバーIDで過去の所属を取得できない');

assert.equal(await get('shopping_list_items/new-item',joined),404,'品物の追加・名称変更前に同名の品物がないことを確認できる');
