import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/infrastructure/services/management_functions.dart';
import 'package:memora/presentation/notifiers/member/membership_notifier.dart';
import 'package:memora/domain/repositories/shopping_list_repository.dart';
import 'package:memora/infrastructure/shopping_list/firestore_shopping_list_store.dart';
import 'package:memora/infrastructure/shopping_list/sqlite_shopping_list_store.dart';

import 'dart:io';

import 'package:memora/composition_root/providers/shared_calendar_cache_providers.dart';
import 'package:memora/application/decorators/repository_guards.g.dart';
import 'package:memora/composition_root/providers/app_availability_providers.dart';
import 'package:memora/infrastructure/repositories/calendar/firestore_calendar_label_repository.dart';
import 'package:memora/infrastructure/repositories/calendar/firestore_calendar_event_repository.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/domain/repositories/calendar/calendar_label_repository.dart';
import 'package:memora/infrastructure/repositories/calendar/sqlite_calendar_label_repository.dart';
import 'package:memora/domain/repositories/calendar/calendar_event_repository.dart';
import 'package:memora/infrastructure/repositories/calendar/sqlite_calendar_event_repository.dart';
import 'package:memora/composition_root/providers/offline_database_provider.dart';
import 'package:memora/infrastructure/repositories/trip/sqlite_trip_entry_repository.dart';
import 'package:memora/infrastructure/repositories/group/sqlite_group_event_repository.dart';
import 'package:memora/infrastructure/repositories/group/sqlite_group_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/sqlite_dvc_point_contract_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/sqlite_dvc_limited_point_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/sqlite_dvc_point_usage_repository.dart';
import 'package:memora/infrastructure/repositories/member/sqlite_member_event_repository.dart';
import 'package:memora/infrastructure/repositories/member/sqlite_member_repository.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/models/app_capabilities.dart';
import 'package:memora/application/exceptions/feature_unavailable_exception.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/domain/repositories/dvc/dvc_limited_point_repository.dart';
import 'package:memora/domain/repositories/dvc/dvc_point_contract_repository.dart';
import 'package:memora/domain/repositories/dvc/dvc_point_usage_repository.dart';
import 'package:memora/domain/repositories/group/group_event_repository.dart';
import 'package:memora/domain/repositories/group/group_repository.dart';
import 'package:memora/domain/repositories/member/member_event_repository.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';
import 'package:memora/domain/repositories/member/member_repository.dart';
import 'package:memora/domain/repositories/trip/trip_entry_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/firestore_dvc_limited_point_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/firestore_dvc_point_contract_repository.dart';
import 'package:memora/infrastructure/repositories/dvc/firestore_dvc_point_usage_repository.dart';
import 'package:memora/infrastructure/repositories/group/firestore_group_event_repository.dart';
import 'package:memora/infrastructure/repositories/group/firestore_group_repository.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_event_repository.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_invitation_repository.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_repository.dart';
import 'package:memora/infrastructure/repositories/trip/firestore_trip_entry_repository.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return RepositoryFactory.create<GroupRepository>(ref: ref);
});

final groupEventRepositoryProvider = Provider<GroupEventRepository>((ref) {
  return RepositoryFactory.create<GroupEventRepository>(ref: ref);
});

final memberEventRepositoryProvider = Provider<MemberEventRepository>((ref) {
  return RepositoryFactory.create<MemberEventRepository>(ref: ref);
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  return RepositoryFactory.create<MemberRepository>(ref: ref);
});

final memberInvitationRepositoryProvider = Provider<MemberInvitationRepository>(
  (ref) {
    return RepositoryFactory.create<MemberInvitationRepository>(ref: ref);
  },
);

final tripEntryRepositoryProvider = Provider<TripEntryRepository>((ref) {
  return RepositoryFactory.create<TripEntryRepository>(ref: ref);
});

final dvcPointContractRepositoryProvider = Provider<DvcPointContractRepository>(
  (ref) {
    return RepositoryFactory.create<DvcPointContractRepository>(ref: ref);
  },
);

final dvcLimitedPointRepositoryProvider = Provider<DvcLimitedPointRepository>((
  ref,
) {
  return RepositoryFactory.create<DvcLimitedPointRepository>(ref: ref);
});

final dvcPointUsageRepositoryProvider = Provider<DvcPointUsageRepository>((
  ref,
) {
  return RepositoryFactory.create<DvcPointUsageRepository>(ref: ref);
});

final managementSaveProvider = Provider<ManagementSave>((ref) {
  Future<Map<String, dynamic>> save(
    String name,
    String id,
    Map<String, dynamic> changes,
    int? version,
  ) {
    final operation = managementOperation(
      name,
      id,
      changes,
      version,
      ref.read(ensureAppAvailableForMutationProvider),
    );
    return ref.read(membershipNotifierProvider.notifier).run(operation);
  }

  return save;
});

class RepositoryFactory {
  static T create<T extends Object>({required Ref ref}) {
    final mode = ref.watch(appModeProvider);
    return guardRepository<T>(
      _createRepositoryByMode<T>(mode, ref: ref),
      ref.watch(ensureAppAvailableForMutationProvider),
    );
  }

  static T _createRepositoryByMode<T extends Object>(
    AppMode mode, {
    required Ref ref,
  }) {
    switch (mode) {
      case AppMode.online:
        return _createFirestoreRepository<T>(ref: ref);
      case AppMode.offline:
        if (T == ShoppingListRepository) {
          return SqliteShoppingListStore(ref.watch(offlineDatabaseProvider))
              as T;
        }
        if (T == CalendarLabelRepository) {
          return SqliteCalendarLabelRepository(
            ref.watch(offlineDatabaseProvider),
          ) as T;
        }
        if (T == CalendarEventRepository) {
          return SqliteCalendarEventRepository(
            ref.watch(offlineDatabaseProvider),
          ) as T;
        }
        if (T == TripEntryRepository) {
          return SqliteTripEntryRepository(ref.watch(offlineDatabaseProvider))
              as T;
        }
        if (T == GroupEventRepository) {
          return SqliteGroupEventRepository(ref.watch(offlineDatabaseProvider))
              as T;
        }
        if (T == GroupRepository) {
          return SqliteGroupRepository(ref.watch(offlineDatabaseProvider)) as T;
        }
        if (T == DvcPointContractRepository) {
          return SqliteDvcPointContractRepository(
            ref.watch(offlineDatabaseProvider),
          ) as T;
        }
        if (T == DvcLimitedPointRepository) {
          return SqliteDvcLimitedPointRepository(
            ref.watch(offlineDatabaseProvider),
          ) as T;
        }
        if (T == DvcPointUsageRepository) {
          return SqliteDvcPointUsageRepository(
            ref.watch(offlineDatabaseProvider),
          ) as T;
        }
        if (T == MemberEventRepository) {
          return SqliteMemberEventRepository(ref.watch(offlineDatabaseProvider))
              as T;
        }
        if (T == MemberRepository) {
          return SqliteMemberRepository(ref.watch(offlineDatabaseProvider))
              as T;
        }
        if (T == MemberInvitationRepository) {
          throw const FeatureUnavailableException(
            AppFeature.invitations,
            'この機能はオンラインモードで利用できます。',
          );
        }
        throw ArgumentError('Unknown repository type: $T');
    }
  }

  static T _createFirestoreRepository<T>({required Ref ref}) {
    if (T == ShoppingListRepository) {
      return FirestoreShoppingListStore(ref.watch(firebaseFirestoreProvider))
          as T;
    }
    if (T == CalendarEventRepository) {
      return FirestoreCalendarEventRepository(
        firestore: ref.watch(firebaseFirestoreProvider),
        sharedCache: Platform.isAndroid
            ? ref.watch(sharedCalendarCacheProvider)
            : null,
        currentOwnerId: Platform.isAndroid
            ? ref.watch(onlineCalendarCacheOwnerProvider)
            : null,
      ) as T;
    }
    if (T == CalendarLabelRepository) {
      return FirestoreCalendarLabelRepository(
        firestore: ref.watch(firebaseFirestoreProvider),
      ) as T;
    }
    if (T == MemberRepository) {
      return FirestoreMemberRepository(ref.watch(managementSaveProvider)) as T;
    }
    if (T == GroupRepository) {
      return FirestoreGroupRepository(ref.watch(managementSaveProvider)) as T;
    }
    if (T == MemberInvitationRepository) {
      return FirestoreMemberInvitationRepository(
        ref.watch(managementSaveProvider),
      ) as T;
    }
    if (T == MemberEventRepository) {
      return FirestoreMemberEventRepository() as T;
    }

    if (T == GroupEventRepository) {
      return FirestoreGroupEventRepository() as T;
    }
    if (T == TripEntryRepository) {
      return FirestoreTripEntryRepository() as T;
    }
    if (T == DvcPointContractRepository) {
      return FirestoreDvcPointContractRepository() as T;
    }
    if (T == DvcLimitedPointRepository) {
      return FirestoreDvcLimitedPointRepository() as T;
    }
    if (T == DvcPointUsageRepository) {
      return FirestoreDvcPointUsageRepository() as T;
    }
    throw ArgumentError('Unknown repository type: $T');
  }
}

final calendarEventRepositoryProvider = Provider<CalendarEventRepository>(
  (ref) => RepositoryFactory.create<CalendarEventRepository>(ref: ref),
);

final calendarLabelRepositoryProvider = Provider<CalendarLabelRepository>(
  (ref) => RepositoryFactory.create<CalendarLabelRepository>(ref: ref),
);
