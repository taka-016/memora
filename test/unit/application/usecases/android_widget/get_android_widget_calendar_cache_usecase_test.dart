import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/models/calendar_widget_group_data.dart';
import 'package:memora/application/services/current_user_service.dart';
import 'package:memora/domain/entities/account/user.dart';
import 'package:memora/domain/entities/calendar/calendar_event_override.dart';
import 'package:memora/application/queries/calendar/calendar_event_query_service.dart';
import 'package:memora/application/queries/calendar/calendar_label_query_service.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora/application/usecases/android_widget/get_android_widget_calendar_cache_usecase.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'get_android_widget_calendar_cache_usecase_test.mocks.dart';
import '../../../../helpers/test_exception.dart';

import 'package:memora/application/exceptions/calendar_trip_load_exception.dart';

@GenerateNiceMocks([
  MockSpec<CalendarEventQueryService>(),
  MockSpec<CalendarLabelQueryService>(),
  MockSpec<CurrentUserService>(),
])
void main() {
  test('オフラインの旅行取得失敗でも旅程を表示し取得エラーを残す', () async {
    final event = CalendarEventDto(
      id: 'item',
      groupId: 'g',
      title: '朝食',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'trip',
      itineraryItemId: 'item',
    );
    final events = MockCalendarEventQueryService();
    when(events.getCalendarEventsByGroupId(any, period: anyNamed('period')))
        .thenAnswer((_) async => []);
    final usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: MockCalendarLabelQueryService(),
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.offline,
      loadItineraries: (_, _) async => throw CalendarTripLoadException([event]),
    );
    final cache = (await usecase.execute([
      const GroupDto(id: 'g', ownerId: 'o', name: '家族', members: []),
    ], DateTime(2026, 12)))!;
    final day = (cache['days'] as List).singleWhere(
      (d) => d['date'] == '2026-12-02',
    );
    expect((day['events'] as List).single['source'], 'itinerary');
    expect(cache['itineraryLoadError'], isNotEmpty);
  });

  test('通常予定の更新に成功しても旅程取得に失敗した場合は同期完了にしない', () async {
    final usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: MockCalendarEventQueryService(),
      labels: MockCalendarLabelQueryService(),
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      loadSharedGroup:
          (_, _, periods, {required force, required forceLabels}) async =>
              CalendarWidgetGroupData(
                eventsByPeriod: {for (final p in periods) p: []},
                labels: [],
                synchronizedPeriods: periods.toSet(),
              ),
      loadSharedItineraries:
          (_, _, periods, {required force, required forceLabels}) async =>
              const CalendarWidgetGroupData(
                eventsByPeriod: {},
                labels: [],
                loadError: '旅程を取得できませんでした',
              ),
    );
    final cache = (await usecase.execute(
      [const GroupDto(id: 'g', ownerId: 'o', name: '家族', members: [])],
      DateTime(2026, 12),
      ownerId: 'owner',
    ))!;
    expect(cache['synchronized'], isFalse);
  });

  test('旅程の共有月キャッシュと更新検知用ファイルをウィジェットへ引き継ぐ', () async {
    final usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: MockCalendarEventQueryService(),
      labels: MockCalendarLabelQueryService(),
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      loadSharedGroup:
          (_, _, periods, {required force, required forceLabels}) async =>
              CalendarWidgetGroupData(
                eventsByPeriod: {for (final p in periods) p: []},
                labels: [],
              ),
      loadSharedItineraries:
          (_, _, periods, {required force, required forceLabels}) async =>
              CalendarWidgetGroupData(
                eventsByPeriod: {
                  for (final p in periods)
                    p: [
                      CalendarEventDto(
                        id: 'item',
                        groupId: 'g',
                        title: '旅程',
                        startDateTime: DateTime(2026, 12, 2, 8),
                        endDateTime: DateTime(2026, 12, 2, 9),
                        isAllDay: false,
                        source: CalendarEventSource.itinerary,
                        tripId: 'trip',
                        itineraryItemId: 'item',
                      ),
                    ],
                },
                labels: [],
                sourceFiles: {'itinerary.json': 25},
              ),
    );
    final cache = (await usecase.execute(
      [const GroupDto(id: 'g', ownerId: 'o', name: '家族', members: [])],
      DateTime(2026, 12),
      ownerId: 'owner',
    ))!;
    final day = (cache['days'] as List).singleWhere(
      (d) => d['date'] == '2026-12-02',
    );
    expect((day['events'] as List).single['source'], 'itinerary');
    expect(cache['sourceFiles'], containsPair('itinerary.json', 25));
  });
  test('旅程の取得失敗でも通常の予定を公開し旅程取得エラーを残す', () async {
    final events = MockCalendarEventQueryService();
    final labels = MockCalendarLabelQueryService();
    when(events.getCalendarEventsByGroupId(any, period: anyNamed('period')))
        .thenAnswer(
          (_) async => [
            CalendarEventDto(
              id: 'event',
              groupId: 'g',
              title: '予定',
              startDateTime: DateTime(2026, 12, 2, 8),
              endDateTime: DateTime(2026, 12, 2, 9),
              isAllDay: false,
            ),
          ],
        );
    final usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.offline,
      loadItineraries: (_, _) async => throw TestException('旅程取得失敗'),
    );
    final cache = (await usecase.execute([
      const GroupDto(id: 'g', ownerId: 'o', name: '家族', members: []),
    ], DateTime(2026, 12)))!;
    final day = (cache['days'] as List).singleWhere(
      (d) => d['date'] == '2026-12-02',
    );
    expect((day['events'] as List).single['title'], '予定');
    expect(cache['itineraryLoadError'], isNotEmpty);
  });
  test('ウィジェットに通常予定と同じIDの旅程と編集先を混在させる', () async {
    final source = MockCalendarEventQueryService();
    final labels = MockCalendarLabelQueryService();
    final itinerary = CalendarEventDto(
      id: 'same',
      groupId: 'group',
      title: '旅程',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'trip',
      itineraryItemId: 'same',
    );
    when(
      source.getCalendarEventsByGroupId(any, period: anyNamed('period')),
    ).thenAnswer(
      (_) async => [
        itinerary.copyWith(source: CalendarEventSource.calendar, title: '予定'),
      ],
    );
    final usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: source,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.offline,
      loadItineraries: (_, period) async => [itinerary],
    );
    final cache = (await usecase.execute([
      const GroupDto(id: 'group', ownerId: 'o', name: '家族', members: []),
    ], DateTime(2026, 12)))!;
    final day = (cache['days'] as List).singleWhere(
      (d) => d['date'] == '2026-12-02',
    );
    final items = day['events'] as List;
    expect(items, hasLength(2));
    final item = items.singleWhere((e) => e['source'] == 'itinerary');
    expect(item['tripId'], 'trip');
    expect(item['itineraryItemId'], 'same');
  });
  late MockCalendarEventQueryService events;
  late MockCalendarLabelQueryService labels;
  late GetAndroidWidgetCalendarCacheUsecase usecase;
  const group = GroupDto(
    id: 'group',
    ownerId: 'owner',
    name: '家族',
    members: [],
  );

  setUp(() {
    events = MockCalendarEventQueryService();
    labels = MockCalendarLabelQueryService();
    usecase = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.offline,
    );
  });

  CalendarEventDto event(
    String id,
    DateTime start,
    DateTime end, {
    bool allDay = true,
    String? rule,
  }) => CalendarEventDto(
    id: id,
    groupId: 'group',
    labelType: 'group',
    title: id,
    startDateTime: start,
    endDateTime: end,
    isAllDay: allDay,
    recurrenceRule: rule,
  );

  for (final month in [DateTime(2026, 11), DateTime(2016, 1)]) {
    test('${month.year}年${month.month}月への移動は3か月とグリッドの期間だけ取得する', () async {
      await usecase.execute([group], month);
      final period =
          verify(
                events.getCalendarEventsByGroupId(
                  'group',
                  period: captureAnyNamed('period'),
                ),
              ).captured.single
              as CalendarEventPeriod;
      expect(period.from, DateTime(month.year, month.month - 1, -5));
      expect(period.to, DateTime(month.year, month.month + 2, 7));
    });
  }

  test('公開月が離れていても前後月を取得して繰り返しと取消を反映する', () async {
    final december = DateTime(2026, 12);
    final march = DateTime(2026, 3);
    final january = CalendarEventPeriod.forCalendarMonth(DateTime(2027, 1));
    final april = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 4));
    final online = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      loadSharedGroup:
          (_, groupId, periods, {required force, required forceLabels}) async {
            expect(periods, [
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 2)),
              CalendarEventPeriod.forCalendarMonth(march),
              april,
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 11)),
              CalendarEventPeriod.forCalendarMonth(december),
              january,
            ]);
            return CalendarWidgetGroupData(
              labels: [],
              eventsByPeriod: {
                for (final period in periods)
                  period: [
                    if (period.from == DateTime(2026, 11))
                      event(
                        '前月の予定',
                        DateTime.utc(2026, 11, 30),
                        DateTime.utc(2026, 12, 1),
                      ),
                    if (period == january)
                      event(
                        '毎日',
                        DateTime.utc(2027, 1, 1),
                        DateTime.utc(2027, 1, 2),
                        rule: 'FREQ=DAILY;COUNT=3',
                      ).copyWith(
                        overrides: [
                          CalendarEventOverride(
                            originalStartDateTime: DateTime.utc(2027, 1, 2),
                          ),
                        ],
                      ),
                    if (period == april)
                      event(
                        '翌月の予定',
                        DateTime.utc(2026, 4, 1),
                        DateTime.utc(2026, 4, 2),
                      ),
                  ],
              },
            );
          },
    );
    final result = (await online.execute(
      [group],
      december,
      ownerId: 'online:a',
      publishedMonths: [march],
    ))!;
    final months = result['months'] as Map;
    expect(months.keys, ['2026-03-01', '2026-12-01']);
    List titles(String month, String date) =>
        ((months[month]['days'] as List).singleWhere(
                  (day) => day['date'] == date,
                )['events']
                as List)
            .map((item) => item['title'])
            .toList();
    expect(titles('2026-03-01', '2026-04-01'), ['翌月の予定']);
    expect(titles('2026-12-01', '2026-11-30'), ['前月の予定']);
    expect(titles('2026-12-01', '2027-01-01'), ['毎日']);
    expect(titles('2026-12-01', '2027-01-02'), isEmpty);
    verifyZeroInteractions(events);
  });

  test('全表示グループで表示月を取得した場合だけ同期完了とする', () async {
    final month = DateTime(2026, 10);
    final previous = CalendarEventPeriod(from: DateTime(2026, 9), to: month);
    final displayed = CalendarEventPeriod(from: month, to: DateTime(2026, 11));
    final next = CalendarEventPeriod(
      from: displayed.to,
      to: DateTime(2026, 12),
    );
    final anotherGroup = group.copyWith(id: 'another');
    var fetched = {previous};
    var skipSecondGroup = false;
    final online = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      loadSharedGroup:
          (_, groupId, periods, {required force, required forceLabels}) async {
            expect(periods, [
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 8)),
              previous,
              displayed,
              next,
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12)),
            ]);
            return CalendarWidgetGroupData(
              eventsByPeriod: {for (final period in periods) period: []},
              labels: [],
              synchronizedPeriods: skipSecondGroup && groupId == anotherGroup.id
                  ? {}
                  : fetched,
            );
          },
    );
    Future<Object?> synchronized() async {
      final cache = await online.execute(
        [group, anotherGroup],
        month,
        ownerId: 'online:account',
      );
      return cache!['synchronized'];
    }

    expect(await synchronized(), isFalse);
    fetched = {displayed};
    skipSecondGroup = true;
    expect(await synchronized(), isFalse);
    skipSecondGroup = false;
    expect(await synchronized(), isTrue);
    verifyZeroInteractions(events);
  });

  test('公開済みの別の月を共有キャッシュから一緒に描き直す', () async {
    final november = DateTime(2026, 11);
    final september = DateTime(2026, 9);
    final earlier = CalendarEventPeriod(
      from: september,
      to: DateTime(2026, 10),
    );
    final later = CalendarEventPeriod(from: november, to: DateTime(2026, 12));
    final saved = event(
      '変更後の予定',
      DateTime.utc(2026, 9, 10),
      DateTime.utc(2026, 9, 11),
    );
    final online = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      loadSharedGroup:
          (_, groupId, periods, {required force, required forceLabels}) async {
            expect(periods, [
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 8)),
              earlier,
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 10)),
              later,
              CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12)),
            ]);
            expect(force, isFalse);
            expect(forceLabels, isTrue);
            return CalendarWidgetGroupData(
              eventsByPeriod: {
                for (final period in periods)
                  period: period == earlier ? [saved] : [],
              },
              labels: [],
            );
          },
    );
    final result = (await online.execute(
      [group],
      november,
      ownerId: 'online:a',
      publishedMonths: [september],
      forceLabels: true,
    ))!;
    final months = result['months'] as Map;
    final day = (months['2026-09-01']['days'] as List).singleWhere(
      (day) => day['date'] == '2026-09-10',
    );
    expect((day['events'] as List).single['title'], '変更後の予定');
    expect(result['month'], '2026-11-01');
    verifyZeroInteractions(events);
  });

  test('前日開始の時刻付き予定より終日を先頭にし各分類内を開始日時順で保存する', () async {
    when(events.getCalendarEventsByGroupId('group', period: anyNamed('period')))
        .thenAnswer(
          (_) async => [
            event(
              '朝',
              DateTime(2026, 11, 2, 1),
              DateTime(2026, 11, 2, 2),
              allDay: false,
            ),
            event('終日当日', DateTime.utc(2026, 11, 2), DateTime.utc(2026, 11, 3)),
            event(
              '前日開始',
              DateTime(2026, 11, 1, 20),
              DateTime(2026, 11, 2, 12),
              allDay: false,
            ),
            event('終日前日', DateTime.utc(2026, 11, 1), DateTime.utc(2026, 11, 3)),
          ],
        );
    final cache = (await usecase.execute([group], DateTime(2026, 11)))!;
    final day = (cache['days'] as List).firstWhere(
      (value) => value['date'] == '2026-11-02',
    );
    expect((day['events'] as List).map((value) => value['title']), [
      '終日前日',
      '終日当日',
      '前日開始',
      '朝',
    ]);
  });

  test('月の前後を含む週を作り、予定名と配色を全件保持する', () async {
    when(events.getCalendarEventsByGroupId('group', period: anyNamed('period')))
        .thenAnswer(
          (_) async => [
            for (var i = 0; i < 4; i++)
              event('予定$i', DateTime(2026, 11, 1), DateTime(2026, 11, 2)),
            event('月またぎ', DateTime(2026, 11, 30), DateTime(2026, 12, 2)),
          ],
        );
    final cache = (await usecase.execute([group], DateTime(2026, 11)))!;
    expect(cache['sourceMode'], 'offline');
    expect(cache['visibleGroupIds'], ['group']);
    final days = cache['days'] as List;
    expect(days[8]['holidayName'], '文化の日');
    expect(days[13]['rokuyo'], '先勝');
    expect(days, hasLength(42));
    expect(days.first['date'], '2026-10-26');
    expect(days.last['date'], '2026-12-06');
    final items = days[6]['events'] as List;
    expect(items.map((e) => e['title']), ['予定0', '予定1', '予定2', '予定3']);
    expect(items.first['color'], '#4CAF50');
    expect(items.first['timeLabel'], '終日');
    expect(items.first['isAllDay'], isTrue);
    expect(
      items.first['startMillis'],
      DateTime(2026, 11, 1).millisecondsSinceEpoch,
    );
    expect(cache['months'], isA<Map>());
    expect((cache['months'] as Map).keys, [
      '2026-10-01',
      '2026-11-01',
      '2026-12-01',
    ]);
    verify(
      events.getCalendarEventsByGroupId('group', period: anyNamed('period')),
    ).called(1);
    verify(labels.getCalendarLabelsByGroupId('group')).called(1);
    expect(days[36]['events'].single['title'], '月またぎ');
  });

  test('繰り返しを展開し、午前0時終了の予定を翌日に表示しない', () async {
    when(events.getCalendarEventsByGroupId('group', period: anyNamed('period')))
        .thenAnswer(
          (_) async => [
            event(
              '毎週',
              DateTime(2026, 10, 26),
              DateTime(2026, 10, 27),
              rule: 'FREQ=WEEKLY;BYDAY=MO',
            ),
            event(
              '夜の予定',
              DateTime(2026, 11, 2, 23),
              DateTime(2026, 11, 3),
              allDay: false,
            ),
          ],
        );
    final days =
        (await usecase.execute([group], DateTime(2026, 11)))!['days'] as List;
    expect((days[7]['events'] as List).map((e) => e['title']), ['毎週', '夜の予定']);
    expect(days[8]['events'], isEmpty);
    expect(days[14]['events'].single['title'], '毎週');
    final firstOccurrence = days[7]['events'][0];
    final secondOccurrence = days[14]['events'].single;
    expect(firstOccurrence['id'], secondOccurrence['id']);
    expect(
      DateTime.parse(firstOccurrence['occurrence'] as String),
      DateTime.utc(2026, 11, 2),
    );
    expect(
      DateTime.parse(secondOccurrence['occurrence'] as String),
      DateTime.utc(2026, 11, 9),
    );
    expect(days[7]['events'][1]['isAllDay'], isFalse);
  });

  test('複数日判定は終日の終了日と時刻付きの午前0時終了を含めない', () async {
    when(
      events.getCalendarEventsByGroupId('group', period: anyNamed('period')),
    ).thenAnswer(
      (_) async => [
        event('終日単日', DateTime.utc(2026, 11, 2), DateTime.utc(2026, 11, 3)),
        event('終日複数日', DateTime.utc(2026, 11, 2), DateTime.utc(2026, 11, 4)),
        event(
          '午前0時終了',
          DateTime(2026, 11, 2, 23),
          DateTime(2026, 11, 3),
          allDay: false,
        ),
        event(
          '日またぎ',
          DateTime(2026, 11, 2, 23),
          DateTime(2026, 11, 3, 1),
          allDay: false,
        ),
      ],
    );
    final cache = (await usecase.execute([group], DateTime(2026, 11)))!;
    final days = cache['days'] as List;
    final first = days.firstWhere((day) => day['date'] == '2026-11-02');
    final flags = {
      for (final item in first['events'] as List)
        item['title']: item['isMultiDay'],
    };
    expect(flags, {
      '終日単日': false,
      '終日複数日': true,
      '午前0時終了': false,
      '日またぎ': true,
    });
    final next = days.firstWhere((day) => day['date'] == '2026-11-03');
    expect((next['events'] as List).map((item) => item['title']), [
      '終日複数日',
      '日またぎ',
    ]);
  });

  test('オンラインではグループ所有者ではなく現在の利用者を端末カレンダーの表示元にする', () async {
    final current = MockCurrentUserService();
    when(current.getCurrentUser()).thenAnswer(
      (_) async => const User(
        id: 'viewer',
        loginId: 'viewer@example.com',
        isVerified: true,
      ),
    );
    final online = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.online,
      currentUser: current,
    );
    final cache = (await online.execute([group], DateTime(2026, 11)))!;
    expect(cache['deviceCalendarOwnerId'], 'viewer');
    expect(
      (cache['days'] as List).expand((day) => day['events'] as List),
      isEmpty,
    );
    verify(current.getCurrentUser()).called(1);
  });

  test('オフラインでは端末カレンダーの利用者を取得しない', () async {
    final current = MockCurrentUserService();
    final offline = GetAndroidWidgetCalendarCacheUsecase(
      events: events,
      labels: labels,
      expander: CalendarRecurrenceExpander(IanaCalendarTimeZone()),
      mode: AppMode.offline,
      currentUser: current,
    );
    final cache = (await offline.execute([group], DateTime(2026, 11)))!;
    expect(cache['deviceCalendarOwnerId'], isNull);
    verifyNever(current.getCurrentUser());
  });

  test('複数グループの同じ予定IDと固定ラベルを元グループ付きで保存する', () async {
    const other = GroupDto(
      id: 'other',
      ownerId: 'owner',
      name: '友人',
      members: [],
      color: '#FF0000',
    );
    for (final id in ['group', 'other']) {
      when(events.getCalendarEventsByGroupId(id, period: anyNamed('period')))
          .thenAnswer(
            (_) async => [
              event(
                '同じID',
                DateTime.utc(2026, 11, 2),
                DateTime.utc(2026, 11, 3),
              ).copyWith(groupId: id),
            ],
          );
    }
    final cache = (await usecase.execute([other, group], DateTime(2026, 11)))!;
    final day = (cache['days'] as List).firstWhere(
      (day) => day['date'] == '2026-11-02',
    );
    expect((day['events'] as List).map((e) => e['groupId']), [
      'group',
      'other',
    ]);
    expect((day['events'] as List).map((e) => e['color']), [
      '#4CAF50',
      '#FF0000',
    ]);
  });

  test('未選択でも日付・祝日・六曜を保持して予定を取得しない', () async {
    final cache = (await usecase.execute([], DateTime(2026, 11)))!;
    final day = (cache['days'] as List).firstWhere(
      (day) => day['date'] == '2026-11-03',
    );
    expect(day['holidayName'], '文化の日');
    expect(day['rokuyo'], isNotEmpty);
    expect(day['events'], isEmpty);
    verifyNever(
      events.getCalendarEventsByGroupId(any, period: anyNamed('period')),
    );
  });
}
