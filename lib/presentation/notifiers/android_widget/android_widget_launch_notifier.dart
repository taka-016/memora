import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/usecases/android_widget/watch_android_widget_launch_uri_usecase.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';
import 'package:memora/presentation/notifiers/startup/startup_common_data_notifier.dart';
import 'package:memora/core/app_logger.dart';

sealed class AndroidWidgetLaunchResolution extends Equatable {
  const AndroidWidgetLaunchResolution({required this.memberId});

  final String memberId;
}

final class AndroidWidgetCalendarLaunchDestination
    extends AndroidWidgetLaunchResolution {
  const AndroidWidgetCalendarLaunchDestination({
    required super.memberId,
    required this.groupId,
    required this.requestId,
    required this.date,
    required this.create,
    this.eventId,
    this.occurrence,
    this.tripId,
    this.itineraryItemId,
    required this.groups,
  });
  final String? groupId;
  final int requestId;
  final DateTime? date;
  final bool create;
  final String? eventId;
  final String? tripId;
  final String? itineraryItemId;
  final DateTime? occurrence;
  final List<GroupDto> groups;
  @override
  List<Object?> get props => [
    memberId,
    groupId,
    requestId,
    date,
    create,
    eventId,
    tripId,
    itineraryItemId,
    occurrence,
    groups,
  ];
}

final class AndroidWidgetSettingsLaunchDestination
    extends AndroidWidgetLaunchResolution {
  const AndroidWidgetSettingsLaunchDestination({required super.memberId});

  @override
  List<Object?> get props => [memberId];
}

final class AndroidWidgetLaunchFailure extends AndroidWidgetLaunchResolution {
  const AndroidWidgetLaunchFailure({required super.memberId});

  @override
  List<Object?> get props => [memberId];
}

class AndroidWidgetLaunchState extends Equatable {
  const AndroidWidgetLaunchState({
    this.pendingCalendarUri,
    this.isSettingsLaunchPending = false,
    this.isInitialUriLoading = false,
    this.isResolving = false,
    this.resolution,
  });
  final Uri? pendingCalendarUri;
  final bool isSettingsLaunchPending;
  final bool isInitialUriLoading;
  final bool isResolving;
  final AndroidWidgetLaunchResolution? resolution;
  @override
  List<Object?> get props => [
    pendingCalendarUri,
    isSettingsLaunchPending,
    isInitialUriLoading,
    isResolving,
    resolution,
  ];
  AndroidWidgetLaunchState copyWith({
    Uri? pendingCalendarUri,
    bool clearPendingCalendarUri = false,
    bool? isSettingsLaunchPending,
    bool? isInitialUriLoading,
    bool? isResolving,
    AndroidWidgetLaunchResolution? resolution,
    bool clearResolution = false,
  }) => AndroidWidgetLaunchState(
    pendingCalendarUri: clearPendingCalendarUri
        ? null
        : pendingCalendarUri ?? this.pendingCalendarUri,
    isSettingsLaunchPending:
        isSettingsLaunchPending ?? this.isSettingsLaunchPending,
    isInitialUriLoading: isInitialUriLoading ?? this.isInitialUriLoading,
    isResolving: isResolving ?? this.isResolving,
    resolution: clearResolution ? null : resolution ?? this.resolution,
  );
}

final androidWidgetLaunchNotifierProvider =
    NotifierProvider<AndroidWidgetLaunchNotifier, AndroidWidgetLaunchState>(
      AndroidWidgetLaunchNotifier.new,
    );

class AndroidWidgetLaunchNotifier extends Notifier<AndroidWidgetLaunchState> {
  int _requestVersion = 0;
  @override
  AndroidWidgetLaunchState build() {
    final usecase = ref.watch(watchAndroidWidgetLaunchUriUsecaseProvider);
    final subscription = usecase.clickedUris.listen(
      _receiveUri,
      onError: (Object error, StackTrace stack) {
        logger.e('ウィジェット起動要求を受信できませんでした', error: error, stackTrace: stack);
      },
    );
    ref.onDispose(() => unawaited(subscription.cancel()));
    unawaited(_loadInitialUri(usecase));
    return const AndroidWidgetLaunchState(isInitialUriLoading: true);
  }

  Future<void> _loadInitialUri(
    WatchAndroidWidgetLaunchUriUsecase usecase,
  ) async {
    final version = _requestVersion;
    try {
      final uri = await usecase.getInitialUri();
      if (!ref.mounted) return;
      if (version == _requestVersion) _receiveUri(uri);
    } catch (error, stack) {
      logger.e('初回のウィジェット起動要求を取得できませんでした', error: error, stackTrace: stack);
    } finally {
      if (ref.mounted) state = state.copyWith(isInitialUriLoading: false);
    }
  }

  void _receiveUri(Uri? uri) {
    if (uri?.scheme.toLowerCase() != 'memorawidget') return;
    final host = uri!.host.toLowerCase();
    if (host != 'opencalendar' && host != 'opensettings') return;
    _requestVersion++;
    state = AndroidWidgetLaunchState(
      pendingCalendarUri: host == 'opencalendar' ? uri : null,
      isSettingsLaunchPending: host == 'opensettings',
      isInitialUriLoading: state.isInitialUriLoading,
    );
  }

  Future<void> resolvePendingLaunch(MemberDto member) async {
    if (state.isResolving) return;
    if (state.isSettingsLaunchPending) {
      state = state.copyWith(
        isSettingsLaunchPending: false,
        resolution: AndroidWidgetSettingsLaunchDestination(memberId: member.id),
      );
      return;
    }
    final uri = state.pendingCalendarUri;
    if (uri == null) return;
    final version = _requestVersion;
    state = state.copyWith(clearPendingCalendarUri: true, isResolving: true);
    AndroidWidgetLaunchResolution resolution = AndroidWidgetLaunchFailure(
      memberId: member.id,
    );
    try {
      final groups =
          ref.read(startupCommonDataNotifierProvider.exists) &&
              ref.read(startupCommonDataOwnerProvider) != null
          ? await ref
                .read(startupCommonDataNotifierProvider.notifier)
                .availableGroups()
          : await ref.read(getGroupsWithMembersUsecaseProvider).execute(member);
      final create = uri.queryParameters['create'] == 'true';
      final groupId = create ? null : uri.queryParameters['groupId'];
      if (groupId == null ||
          groupId.isEmpty ||
          groups.any((g) => g.id == groupId)) {
        resolution = AndroidWidgetCalendarLaunchDestination(
          memberId: member.id,
          requestId: version,
          groupId: groupId,
          groups: groups,
          create: create,
          date: _resolveDate(uri),
          eventId: uri.queryParameters['eventId'],
          tripId: uri.queryParameters['tripId'],
          itineraryItemId: uri.queryParameters['itineraryItemId'],
          occurrence: DateTime.tryParse(
            uri.queryParameters['occurrence'] ?? '',
          ),
        );
      }
    } catch (_) {}
    if (ref.mounted && version == _requestVersion) {
      state = state.copyWith(isResolving: false, resolution: resolution);
    }
  }

  DateTime? _resolveDate(Uri uri) {
    final renderedDay = DateTime.tryParse(
      uri.queryParameters['renderedDay'] ?? '',
    );
    if (renderedDay != null) {
      final now = ref.read(appClockProvider).now().toLocal();
      final today = DateTime(now.year, now.month, now.day);
      if (renderedDay != today) return today;
    }
    return DateTime.tryParse(uri.queryParameters['date'] ?? '');
  }

  AndroidWidgetLaunchResolution? takeResolution(String memberId) {
    final resolution = state.resolution;
    state = state.copyWith(clearResolution: true);
    return resolution?.memberId == memberId ? resolution : null;
  }

  void cancelPendingLaunch() {
    _requestVersion++;
    state = AndroidWidgetLaunchState(
      isInitialUriLoading: state.isInitialUriLoading,
    );
  }
}
