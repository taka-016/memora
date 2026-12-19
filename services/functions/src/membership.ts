import { isDeepStrictEqual } from 'node:util';
type Member = { id: string; accountId?: string; groupCount?: number };
type Link = { memberId: string; groupId: string };
type Membership = { memberId: string; groupIds: string[] };

export function changedMembers(before?: Link, after?: Link) {
  if (before?.memberId === after?.memberId && before?.groupId === after?.groupId) return [];
  return [...new Set([before?.memberId, after?.memberId].filter((id): id is string => !!id))];
}

export function projectMemberships(members: Member[], groups: Set<string>, links: Link[]) {
  const byMember = new Map(members.map(m => [m.id, new Set<string>()]));
  for (const { memberId, groupId } of links) {
    if (groups.has(groupId)) byMember.get(memberId)?.add(groupId);
  }

  const counts = new Map<string, number>();
  const accounts = new Map<string, Membership>();
  for (const member of members) {
    const ids = byMember.get(member.id)!;
    if (member.groupCount !== ids.size) counts.set(member.id, ids.size);
    if (member.accountId) {
      accounts.set(member.accountId, { memberId: member.id, groupIds: [...ids].sort() });
    }
  }
  return { counts, accounts, memberCount: members.length };
}

export class ClaimsTooLargeError extends Error {}

export function claimsFor(previous: Record<string, unknown> = {}, membership?: Membership) {
  const { memberId, groupIds, ...other } = previous;
  const claims = { ...other, ...(membership ?? { groupIds: [] }) };
  if (Buffer.byteLength(JSON.stringify(claims)) > 1000) {
    throw new ClaimsTooLargeError('カスタムクレームが1000バイトを超えるため未反映です。');
  }
  return claims;
}

export function displayChanges(link: Record<string, unknown>, member?: Record<string, unknown>) {
  const changes: Record<string, unknown> = {};
  for (const key of ['displayName', 'birthday', 'gender']) {
    if (!isDeepStrictEqual(link[key], member?.[key])) changes[key] = member?.[key];
  }
  return changes;
}
