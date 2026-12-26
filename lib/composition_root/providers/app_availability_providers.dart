import 'package:memora/presentation/notifiers/app_availability/app_availability_notifier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:memora/application/usecases/app_availability/check_app_availability_usecase.dart';
import 'package:memora/infrastructure/services/firestore_app_availability_source.dart';

final checkAppAvailabilityUsecaseProvider =
    Provider<CheckAppAvailabilityUsecase>((ref) {
      return CheckAppAvailabilityUsecase(
        source: FirestoreAppAvailabilitySource(
          firestore: FirebaseFirestore.instance,
        ),
        loadBuildNumber: () async =>
            int.parse((await PackageInfo.fromPlatform()).buildNumber),
      );
    });

final ensureAppAvailableForMutationProvider = Provider<Future<void> Function()>(
  (ref) {
    return () =>
        ref.read(appAvailabilityNotifierProvider.notifier).ensureAvailable();
  },
);
