import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/application/usecases/trip/get_trip_entries_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/application/usecases/trip/save_calendar_itinerary_item_usecase.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_itinerary_editor_notifier.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';

import '../../../application/usecases/calendar/calendar_usecases_test.mocks.dart'
    show MockCalendarEventQueryService;

import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';
import 'package:mockito/annotations.dart';
import 'package:memora/application/usecases/calendar/calendar_label_management_usecase.dart';

import 'calendar_test_support.mocks.dart';
import '../../../../helpers/fake_watch_calendar_itinerary_events_usecase.dart';
import '../../../../helpers/calendar_group_settings_test_support.dart';
import '../../../../helpers/fake_current_member_notifier.dart';

import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/composition_root/providers/calendar_group_settings_providers.dart';
import 'package:memora/application/usecases/calendar/move_calendar_event_usecase.dart';
import 'package:memora/presentation/features/calendar/calendar_labels_dialog.dart';
import 'package:memora/composition_root/providers/external_calendar_providers.dart';
import 'package:memora/presentation/notifiers/calendar/external_calendar_notifier.dart';
import 'package:memora/application/models/app_capabilities.dart';
import 'package:memora/application/usecases/location/search_locations_usecase.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/composition_root/providers/url_launcher_provider.dart';
import 'package:memora/composition_root/providers/group_providers.dart';

import '../../../../helpers/calendar_group_test_support.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_label_dto.dart';
import 'package:memora/composition_root/providers/calendar_providers.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:memora/presentation/features/calendar/calendar_screen.dart';

import '../../notifiers/calendar/calendar_notifier_test.mocks.dart';

Future<void> calendarTapVisible(WidgetTester tester, Finder target) async {
  if (find
      .ancestor(of: target, matching: find.byType(CalendarEventInputPage))
      .evaluate()
      .isNotEmpty) {
    await tester.ensureVisible(target);
  }
  await tester.tap(target);
}

Finder calendarLabelDropdown() =>
    find.widgetWithText(DropdownMenu<String>, '色ラベル');

const calendarTestDay2 = Key('calendar_day_2026_10_2');
const calendarTestFamily = CalendarLabelDto(
  id: 'family',
  groupId: 'g1',
  name: '家族全員',
  color: '#123ABC',
);

CalendarEventDto calendarTestEvent(String id, String title) => CalendarEventDto(
  id: id,
  groupId: 'g1',
  labelId: 'family',
  title: title,
  startDateTime: DateTime(2026, 10, 2, 9),
  endDateTime: DateTime(2026, 10, 2, 10),
  isAllDay: false,
);

@GenerateMocks([CalendarLabelManagementUsecase])
class CalendarTestHarness {
  final management = MockCalendarLabelManagementUsecase();
  final events = MockGetCalendarEventsUsecase();
  final eventQuery = MockCalendarEventQueryService();
  final labels = MockGetCalendarLabelsUsecase();
  final create = MockCreateCalendarEventUsecase();
  final update = MockUpdateCalendarEventUsecase();
  final delete = MockDeleteCalendarEventUsecase();
  final saveLabel = MockSaveCalendarLabelUsecase();
  final reorder = MockReorderCalendarLabelsUsecase();
  final changeRecurrence = MockChangeCalendarRecurrenceUsecase();
  final savedEvents = <CalendarEventDto>[];
  final savedLabels = <CalendarLabelDto>[calendarTestFamily];

  Future<void> openLabels(WidgetTester tester) async {
    final context = tester.element(find.byType(CalendarScreen));
    showDialog<void>(
      context: context,
      builder: (_) => const CalendarLabelsDialog(groupId: 'g1'),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    AppCapabilities? capabilities,
    SearchLocationsUsecase? locationSearch,
    Future<bool> Function(Uri)? openUrl,
    ExternalCalendarNotifier? externalCalendar,
    double textScale = 1,
    Brightness? brightness,
    DateTime? now,
    MoveCalendarEventUsecase? move,
    GetTripEntriesUsecase? trips,
    GetTripEntryByIdUsecase? trip,
    SaveCalendarItineraryItemUsecase? saveItinerary,
    CalendarScreen? calendar,
    bool noDefaultGroup = false,
  }) async {
    when(eventQuery.getCalendarEventById(any)).thenAnswer((call) async {
      final id = call.positionalArguments.single;
      return savedEvents.where((event) => event.id == id).firstOrNull;
    });
    when(changeRecurrence.execute(any, any, any, changes: anyNamed('changes')))
        .thenAnswer((_) async => null);
    when(management.save(any, any)).thenAnswer((call) async {
      await saveLabel.execute(call.positionalArguments[0] as CalendarLabelDto);
    });
    when(
      management.reorder(
        any,
        any,
        any,
        expectedVersions: anyNamed('expectedVersions'),
      ),
    ).thenAnswer((call) async {
      await reorder.execute(
        call.positionalArguments[0] as String,
        call.positionalArguments[1] as List<String>,
      );
    });
    when(events.execute('g1', period: anyNamed('period')))
        .thenAnswer((_) async => List.of(savedEvents));
    when(labels.execute('g2')).thenAnswer((_) async => []);
    when(labels.execute('g1')).thenAnswer((_) async => List.of(savedLabels));
    when(reorder.execute('g1', any)).thenAnswer((call) async {
      final ids = call.positionalArguments[1] as List<String>;
      final ordered = [
        for (var index = 0; index < ids.length; index++)
          savedLabels
              .firstWhere((label) => label.id == ids[index])
              .copyWith(sortOrder: index),
      ];
      savedLabels
        ..clear()
        ..addAll(ordered);
    });
    when(create.execute(any)).thenAnswer((call) async {
      savedEvents.add(
        (call.positionalArguments.single as CalendarEventDto).copyWith(
          id: 'new',
        ),
      );
      return 'new';
    });
    when(update.execute(any)).thenAnswer((call) async {
      final event = call.positionalArguments.single as CalendarEventDto;
      savedEvents[savedEvents.indexWhere((item) => item.id == event.id)] =
          event;
    });
    when(delete.execute(any)).thenAnswer((call) async {
      savedEvents.removeWhere(
        (event) => event.id == call.positionalArguments.single,
      );
    });
    when(saveLabel.execute(any)).thenAnswer((call) async {
      final input = call.positionalArguments.single as CalendarLabelDto;
      final label = input.id.isEmpty ? input.copyWith(id: 'new-label') : input;
      final index = savedLabels.indexWhere((item) => item.id == label.id);
      if (index < 0) {
        savedLabels.add(label);
      } else {
        savedLabels[index] = label;
      }
      return label;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (trips != null)
            getTripEntriesUsecaseProvider.overrideWithValue(trips),
          if (trip != null)
            getTripEntryByIdUsecaseProvider.overrideWithValue(trip),
          if (saveItinerary != null)
            saveCalendarItineraryItemUsecaseProvider.overrideWithValue(
              saveItinerary,
            ),
          afterCalendarItinerarySavedProvider.overrideWithValue(
            () => (_) async {},
          ),
          watchCalendarItineraryEventsUsecaseProvider.overrideWithValue(
            FakeWatchCalendarItineraryEventsUsecase((_, _) => Stream.value([])),
          ),
          calendarEventQueryServiceProvider.overrideWithValue(eventQuery),
          calendarSettingsOwnerProvider.overrideWithValue('online:owner'),
          calendarGroupSettingsNotifierProvider.overrideWith(
            () => TestCalendarGroupSettingsNotifier(
              defaultGroupId: noDefaultGroup ? null : 'g1',
            ),
          ),
          currentMemberNotifierProvider.overrideWith(
            () => FakeCurrentMemberNotifier.loaded(
              const MemberDto(id: 'owner', displayName: '本人'),
            ),
          ),
          if (move != null)
            moveCalendarEventUsecaseProvider.overrideWithValue(move),
          calendarLabelManagementUsecaseProvider.overrideWithValue(management),
          externalCalendarOwnerProvider.overrideWithValue(null),
          if (externalCalendar != null)
            externalCalendarNotifierProvider.overrideWith(
              () => externalCalendar,
            ),
          if (capabilities != null)
            appCapabilitiesProvider.overrideWithValue(capabilities),
          if (locationSearch != null)
            searchLocationsUsecaseProvider.overrideWithValue(locationSearch),
          if (openUrl != null) openUrlProvider.overrideWithValue(openUrl),
          getGroupWithMembersByIdUsecaseProvider.overrideWithValue(
            calendarTestGroupLoader(),
          ),
          watchCalendarGroupUsecaseProvider.overrideWithValue(null),
          watchCalendarEventsUsecaseProvider.overrideWithValue(null),
          watchCalendarLabelsUsecaseProvider.overrideWithValue(null),
          changeCalendarRecurrenceUsecaseProvider.overrideWithValue(
            changeRecurrence,
          ),
          appClockProvider.overrideWithValue(
            FixedAppClock(now ?? DateTime(2026, 10, 1)),
          ),
          getCalendarEventsUsecaseProvider.overrideWithValue(events),
          getCalendarLabelsUsecaseProvider.overrideWithValue(labels),
          createCalendarEventUsecaseProvider.overrideWithValue(create),
          updateCalendarEventUsecaseProvider.overrideWithValue(update),
          deleteCalendarEventUsecaseProvider.overrideWithValue(delete),
          saveCalendarLabelUsecaseProvider.overrideWithValue(saveLabel),
          reorderCalendarLabelsUsecaseProvider.overrideWithValue(reorder),
        ],
        child: MaterialApp(
          theme: brightness == null ? null : ThemeData(brightness: brightness),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(body: calendar ?? const CalendarScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }
}

Future<void> editCalendarTestEvent(WidgetTester tester) async {
  await tester.tap(find.byTooltip('予定を編集'));
  await tester.pumpAndSettle();
}
