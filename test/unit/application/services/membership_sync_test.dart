import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/services/membership_sync.dart';

void main() {
  test('本人登録直後の所属確認より前にトークンを更新する', () async {
    var refreshed = false;
    var confirmed = false;
    final sync = MembershipSync(
      refresh: () async {
        refreshed = true;
        return {
          'memberId': 'm',
          'groupIds': ['g'],
        };
      },
      registration: () async {
        confirmed = refreshed;
        return ('m', {'g'});
      },
    );
    expect(await sync.waitForRegistration(), isTrue);
    expect(confirmed, isTrue);
  });
  test('招待受理では本人と全所属が一致するまで待つ', () async {
    final responses = <Map<String, dynamic>>[
      {
        'memberId': 'other',
        'groupIds': ['g'],
      },
      {'memberId': 'm'},
      {'memberId': 'm', 'groupIds': []},
      {
        'memberId': 'm',
        'groupIds': ['g'],
      },
    ];
    final sync = MembershipSync(
      refresh: () async => responses.removeAt(0),
      registration: () async => ('m', {'g'}),
      interval: Duration.zero,
    );
    expect(await sync.waitForRegistration(), isTrue);
    expect(responses, isEmpty);
  });
  test('本人登録では所属未設定と空配列を区別する', () async {
    final sync = MembershipSync(
      refresh: () async => {'memberId': 'm'},
      registration: () async => ('m', <String>{}),
      timeout: Duration.zero,
    );
    expect(await sync.waitForRegistration(), isFalse);
  });
  test('参加と解除で対象の所属の変化を待つ', () async {
    final groups = [
      [],
      ['g'],
      ['g'],
      [],
    ];
    final sync = MembershipSync(
      refresh: () async => {'memberId': 'm', 'groupIds': groups.removeAt(0)},
      registration: () async => ('m', <String>{}),
      interval: Duration.zero,
    );
    expect(await sync.waitForGroup('m', 'g', joined: true), isTrue);
    expect(await sync.waitForGroup('m', 'g', joined: false), isTrue);
    expect(groups, isEmpty);
  });
}
