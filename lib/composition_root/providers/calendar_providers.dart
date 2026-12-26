import 'package:memora/infrastructure/services/device_time_zone.dart';
import 'package:memora/application/usecases/calendar/calendar_event_mutation_usecase.dart';
import 'package:memora/composition_root/providers/shared_calendar_cache_providers.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/usecases/calendar/move_calendar_event_usecase.dart';
import 'package:memora/application/usecases/calendar/calendar_label_management_usecase.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/application/usecases/calendar/watch_calendar_group_usecase.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_group_watch_query_service.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:memora/application/usecases/calendar/watch_calendar_events_usecase.dart';
import 'package:memora/application/usecases/calendar/watch_calendar_labels_usecase.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_label_watch_query_service.dart';
import 'package:memora/application/usecases/calendar/change_calendar_recurrence_usecase.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';
import 'package:memora/application/usecases/calendar/reorder_calendar_labels_usecase.dart';
import 'package:memora/application/services/calendar_default_duration_storage.dart';
import 'package:memora/infrastructure/services/shared_preferences_calendar_default_duration_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/factories/repository_factory.dart';
import 'package:memora/application/usecases/calendar/get_calendar_events_usecase.dart';
import 'package:memora/application/usecases/calendar/get_calendar_labels_usecase.dart';
import 'package:memora/application/usecases/calendar/create_calendar_event_usecase.dart';
import 'package:memora/application/usecases/calendar/update_calendar_event_usecase.dart';
import 'package:memora/application/usecases/calendar/delete_calendar_event_usecase.dart';
import 'package:memora/application/usecases/calendar/save_calendar_label_usecase.dart';
import 'package:memora/application/usecases/calendar/delete_calendar_label_usecase.dart';

final getCalendarEventsUsecaseProvider = Provider<GetCalendarEventsUsecase>(
  (ref) =>
      GetCalendarEventsUsecase(ref.watch(calendarEventQueryServiceProvider)),
);

final getCalendarEventByIdProvider =
    Provider<Future<CalendarEventDto?> Function(String)>(
      (ref) =>
          ref.watch(calendarEventQueryServiceProvider).getCalendarEventById,
    );

final getCalendarLabelsUsecaseProvider = Provider<GetCalendarLabelsUsecase>(
  (ref) =>
      GetCalendarLabelsUsecase(ref.watch(calendarLabelQueryServiceProvider)),
);

final createCalendarEventUsecaseProvider = Provider<CreateCalendarEventUsecase>(
  (ref) =>
      CreateCalendarEventUsecase(ref.watch(calendarEventRepositoryProvider)),
);

final updateCalendarEventUsecaseProvider = Provider<UpdateCalendarEventUsecase>(
  (ref) =>
      UpdateCalendarEventUsecase(ref.watch(calendarEventRepositoryProvider)),
);

final deleteCalendarEventUsecaseProvider = Provider<DeleteCalendarEventUsecase>(
  (ref) =>
      DeleteCalendarEventUsecase(ref.watch(calendarEventRepositoryProvider)),
);

final saveCalendarLabelUsecaseProvider = Provider<SaveCalendarLabelUsecase>(
  (ref) => SaveCalendarLabelUsecase(ref.watch(calendarLabelRepositoryProvider)),
);

final deleteCalendarLabelUsecaseProvider = Provider<DeleteCalendarLabelUsecase>(
  (ref) =>
      DeleteCalendarLabelUsecase(ref.watch(calendarLabelRepositoryProvider)),
);

final calendarDefaultDurationStorageProvider =
    Provider<CalendarDefaultDurationStorage>(
      (ref) => const SharedPreferencesCalendarDefaultDurationStorage(),
    );

final reorderCalendarLabelsUsecaseProvider =
    Provider<ReorderCalendarLabelsUsecase>(
      (ref) => ReorderCalendarLabelsUsecase(
        ref.watch(calendarLabelRepositoryProvider),
      ),
    );

final deviceTimeZoneProvider = FutureProvider.autoDispose<String?>(
  (ref) => readDeviceTimeZone(),
);

final calendarRecurrenceExpanderProvider = Provider<CalendarRecurrenceExpander>(
  (ref) => CalendarRecurrenceExpander(IanaCalendarTimeZone()),
);

final changeCalendarRecurrenceUsecaseProvider =
    Provider<ChangeCalendarRecurrenceUsecase>(
      (ref) => ChangeCalendarRecurrenceUsecase(
        ref.watch(calendarEventRepositoryProvider),
        ref.watch(calendarRecurrenceExpanderProvider),
        queryService: ref.watch(calendarEventQueryServiceProvider),
      ),
    );

final watchCalendarEventsUsecaseProvider =
    Provider<WatchCalendarEventsUsecase?>((ref) {
      if (ref.watch(appModeProvider) == AppMode.offline) return null;
      return WatchCalendarEventsUsecase.withWatcher(
        ref
            .watch(firestoreCalendarEventQueriesProvider)
            .watchCalendarScreenEvents,
      );
    });

final watchCalendarLabelsUsecaseProvider =
    Provider<WatchCalendarLabelsUsecase?>((ref) {
      if (ref.watch(appModeProvider) == AppMode.offline) return null;
      return WatchCalendarLabelsUsecase(
        FirestoreCalendarLabelWatchQueryService(
          firestore: ref.watch(firebaseFirestoreProvider),
          sharedCache: ref.watch(sharedCalendarCacheProvider),
          currentOwnerId: ref.watch(onlineCalendarCacheOwnerProvider),
        ),
      );
    });

final watchCalendarGroupUsecaseProvider = Provider<WatchCalendarGroupUsecase?>((
  ref,
) {
  if (ref.watch(appModeProvider) == AppMode.offline) return null;
  return WatchCalendarGroupUsecase(
    FirestoreCalendarGroupWatchQueryService(
      ref.watch(firebaseFirestoreProvider),
    ),
  );
});

final moveCalendarEventUsecaseProvider = Provider<MoveCalendarEventUsecase>(
  (ref) => MoveCalendarEventUsecase(
    ref.watch(calendarEventRepositoryProvider),
    ref.watch(getGroupsWithMembersUsecaseProvider),
  ),
);
final calendarLabelManagementUsecaseProvider =
    Provider<CalendarLabelManagementUsecase>(
      (ref) => CalendarLabelManagementUsecase(
        ref.watch(calendarLabelRepositoryProvider),
        ref.watch(getGroupWithMembersByIdUsecaseProvider),
      ),
    );

final calendarEventMutationUsecaseProvider =
    Provider<CalendarEventMutationUsecase>(
      (ref) => CalendarEventMutationUsecase(
        create: () => ref.read(createCalendarEventUsecaseProvider),
        update: () => ref.read(updateCalendarEventUsecaseProvider),
        deleteEvent: () => ref.read(deleteCalendarEventUsecaseProvider),
        move: () => ref.read(moveCalendarEventUsecaseProvider),
        changeRecurrence: () =>
            ref.read(changeCalendarRecurrenceUsecaseProvider),
      ),
    );
