import 'package:memora/presentation/features/shopping_list/shopping_list_group_selection.dart';
import 'package:memora/presentation/features/shopping_list/shopping_list_page.dart';
import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';
import 'package:memora/application/dtos/calendar/calendar_event_draft_dto.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memora/presentation/app/top_page.dart';
import 'package:memora/presentation/features/calendar/calendar_screen.dart';
import 'package:memora/presentation/features/auth/auth_guard.dart';
import 'package:memora/presentation/features/auth/auth_initialization_view.dart';
import 'package:memora/presentation/features/auth/login_page.dart';
import 'package:memora/presentation/features/dvc/dvc_point_calculation_screen.dart';
import 'package:memora/presentation/features/group/group_management.dart';
import 'package:memora/presentation/features/map/map_screen.dart';
import 'package:memora/presentation/features/member/member_management.dart';
import 'package:memora/presentation/features/setting/settings.dart';
import 'package:memora/presentation/features/timeline/group_timeline_navigation_view.dart';
import 'package:memora/presentation/features/trip/trip_management.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/notifiers/timeline/group_timeline_group_selection_notifier.dart';

part 'app_routes.g.dart';

List<RouteBase> get appRoutes => $appRoutes;

enum AppNavigationItem {
  groupTimeline,
  calendar,
  shoppingList,
  map,
  memberManagement,
  groupManagement,
  settings,
}

@TypedGoRoute<AppRootRoute>(path: '/')
class AppRootRoute extends GoRouteData with $AppRootRoute {
  const AppRootRoute();

  @override
  String redirect(BuildContext context, GoRouterState state) {
    return const CalendarRoute().location;
  }
}

AppNavigationItem appNavigationItemForLocation(String location) {
  if (location == const CalendarRoute().location ||
      location.startsWith('${const CalendarRoute().location}/')) {
    return AppNavigationItem.calendar;
  }
  if (location == const ShoppingListGroupsRoute().location ||
      location.startsWith('${const ShoppingListGroupsRoute().location}/')) {
    return AppNavigationItem.shoppingList;
  }
  if (location == const MapRoute().location) {
    return AppNavigationItem.map;
  }
  if (location == const MemberManagementRoute().location) {
    return AppNavigationItem.memberManagement;
  }
  if (location == const GroupManagementRoute().location) {
    return AppNavigationItem.groupManagement;
  }
  if (location == const SettingsRoute().location) {
    return AppNavigationItem.settings;
  }
  return AppNavigationItem.groupTimeline;
}

@TypedGoRoute<LoadingRoute>(path: '/loading')
class LoadingRoute extends GoRouteData with $LoadingRoute {
  const LoadingRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return const NoTransitionPage<void>(
      child: Scaffold(body: AuthInitializationView()),
    );
  }
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return const NoTransitionPage<void>(child: LoginPage());
  }
}

@TypedGoRoute<MemberSetupRoute>(path: '/member-setup')
class MemberSetupRoute extends GoRouteData with $MemberSetupRoute {
  const MemberSetupRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return const NoTransitionPage<void>(
      child: AuthGuard(child: SizedBox.shrink()),
    );
  }
}

@TypedShellRoute<AppShellRoute>(
  routes: <TypedRoute<RouteData>>[
    TypedGoRoute<GroupListRoute>(
      path: '/groups',
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<GroupTimelineRoute>(
          path: ':groupId/timeline',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<TripManagementRoute>(path: 'trips/:year'),
            TypedGoRoute<DvcPointCalculationRoute>(path: 'dvc'),
          ],
        ),
      ],
    ),
    TypedGoRoute<CalendarRoute>(path: '/calendar'),
    TypedGoRoute<ShoppingListGroupsRoute>(
      path: '/shopping-list',
      routes: [TypedGoRoute<ShoppingListRoute>(path: ':groupId')],
    ),
    TypedGoRoute<MapRoute>(path: '/map'),
    TypedGoRoute<MemberManagementRoute>(path: '/members'),
    TypedGoRoute<GroupManagementRoute>(path: '/group-management'),
    TypedGoRoute<SettingsRoute>(path: '/settings'),
  ],
)
class AppShellRoute extends ShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return TopPage(
      selectedItem: appNavigationItemForLocation(state.uri.path),
      child: navigator,
    );
  }
}

class GroupListRoute extends GoRouteData with $GroupListRoute {
  const GroupListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const _GroupTimelineRoutePage();
  }
}

class GroupTimelineRoute extends GoRouteData with $GroupTimelineRoute {
  const GroupTimelineRoute({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return _GroupTimelineRoutePage(groupId: groupId);
  }
}

class TripManagementRoute extends GoRouteData with $TripManagementRoute {
  const TripManagementRoute({
    required this.groupId,
    required this.year,
    @TypedQueryParameter(name: 'trip-id') this.tripId,
  });

  final String groupId;
  final int year;
  final String? tripId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return _GroupRouteGuard(
      groupId: groupId,
      builder: (context) => Material(
        child: TripManagement(
          groupId: groupId,
          year: year,
          initialTripId: tripId,
          onBackPressed: context.pop,
        ),
      ),
    );
  }
}

class DvcPointCalculationRoute extends GoRouteData
    with $DvcPointCalculationRoute {
  const DvcPointCalculationRoute({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return _GroupRouteGuard(
      groupId: groupId,
      builder: (context) => Material(
        child: DvcPointCalculationScreen(
          groupId: groupId,
          onBackPressed: context.pop,
        ),
      ),
    );
  }
}

class CalendarRoute extends GoRouteData with $CalendarRoute {
  const CalendarRoute({
    this.groupId,
    this.date,
    this.create = false,
    this.request = 0,
    this.eventId,
    this.occurrence,
    this.title,
    this.memo,
    this.locationName,
    this.end,
    this.isAllDay,
    this.tripId,
    this.itineraryItemId,
  });
  final String? groupId;
  final String? date;
  final bool create;
  final int request;
  final String? eventId;
  final String? occurrence;
  final String? title;
  final String? memo;
  final String? locationName;
  final String? end;
  final bool? isAllDay;
  final String? tripId;
  final String? itineraryItemId;
  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (create) {
      return _CalendarEventInputRoutePage(
        key: ValueKey(request),
        date: DateTime.tryParse(date ?? ''),
        draft: isAllDay == null
            ? null
            : CalendarEventDraftDto(
                title: title ?? '',
                memo: memo ?? '',
                locationName: locationName ?? '',
                start: DateTime.tryParse(date ?? ''),
                end: DateTime.tryParse(end ?? ''),
                isAllDay: isAllDay!,
              ),
      );
    }
    return Material(
      child: CalendarScreen(
        initialEventGroupId: groupId,
        initialDate: DateTime.tryParse(date ?? ''),
        initialRequest: request,
        initialEventId: eventId,
        initialOccurrence: DateTime.tryParse(occurrence ?? ''),
        initialTripId: tripId,
        initialItineraryItemId: itineraryItemId,
      ),
    );
  }
}

class _CalendarEventInputRoutePage extends ConsumerStatefulWidget {
  const _CalendarEventInputRoutePage({super.key, this.date, this.draft});
  final DateTime? date;
  final CalendarEventDraftDto? draft;

  @override
  ConsumerState<_CalendarEventInputRoutePage> createState() =>
      _CalendarEventInputRoutePageState();
}

class _CalendarEventInputRoutePageState
    extends ConsumerState<_CalendarEventInputRoutePage> {
  bool _started = false;
  late final DateTime _date = widget.date ?? ref.read(appClockProvider).now();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(calendarGroupSettingsNotifierProvider);
    if (settings.canUseSettings) _started = true;
    if (!_started) {
      return Center(
        child: settings.loadFailed || settings.groupsError.isNotEmpty
            ? TextButton(
                onPressed: () async {
                  final member = ref.read(currentMemberNotifierProvider).member;
                  if (!settings.groupsReady && member != null) {
                    await ref
                        .read(
                          groupTimelineGroupSelectionNotifierProvider.notifier,
                        )
                        .load(member);
                  }
                  if (mounted) {
                    await ref
                        .read(calendarGroupSettingsNotifierProvider.notifier)
                        .reload();
                  }
                },
                child: Text(
                  settings.groupsError.isNotEmpty
                      ? settings.groupsError
                      : settings.error,
                ),
              )
            : const CircularProgressIndicator(),
      );
    }
    return CalendarEventInputPage(
      date: _date,
      initialDraft: widget.draft,
      onSaved: (savedDay) =>
          CalendarRoute(date: savedDay.toIso8601String()).go(context),
      onCancelled: () =>
          CalendarRoute(date: _date.toIso8601String()).go(context),
    );
  }
}

class ShoppingListGroupsRoute extends GoRouteData
    with $ShoppingListGroupsRoute {
  const ShoppingListGroupsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => Material(
    child: ShoppingListGroupSelection(
      onSelect: (group) => ShoppingListRoute(groupId: group.id).go(context),
    ),
  );
}

class ShoppingListRoute extends GoRouteData with $ShoppingListRoute {
  const ShoppingListRoute({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, GoRouterState state) => Consumer(
    builder: (context, ref, _) {
      final member = ref.watch(currentMemberNotifierProvider).member;
      final selection = ref.watch(groupTimelineGroupSelectionNotifierProvider);
      void goBack() => const ShoppingListGroupsRoute().go(context);
      if (member != null &&
          selection.memberId == member.id &&
          selection.status == GroupTimelineGroupSelectionStatus.loaded) {
        final group = selection.groups
            .where((group) => group.id == groupId)
            .firstOrNull;
        if (group != null) {
          return ShoppingListPage(
            groupId: groupId,
            groupName: group.name,
            onBack: goBack,
          );
        }
        return Material(
          child: Center(
            child: TextButton(
              onPressed: goBack,
              child: const Text('グループ一覧へ戻る'),
            ),
          ),
        );
      }
      return _GroupRouteGuard(
        groupId: groupId,
        builder: (_) => const SizedBox.shrink(),
      );
    },
  );
}

class MapRoute extends GoRouteData with $MapRoute {
  const MapRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return Consumer(
      builder: (context, ref, _) {
        return Material(child: const MapScreen());
      },
    );
  }
}

class MemberManagementRoute extends GoRouteData with $MemberManagementRoute {
  const MemberManagementRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const Material(child: MemberManagement());
  }
}

class GroupManagementRoute extends GoRouteData with $GroupManagementRoute {
  const GroupManagementRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const Material(child: GroupManagement());
  }
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const Material(child: Settings());
  }
}

class _GroupTimelineRoutePage extends ConsumerWidget {
  const _GroupTimelineRoutePage({this.groupId});

  final String? groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMember = ref.watch(currentMemberNotifierProvider).member;
    if (currentMember == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Material(
      child: GroupTimelineNavigationView(
        currentMember: currentMember,
        groupId: groupId,
      ),
    );
  }
}

class _GroupRouteGuard extends ConsumerWidget {
  const _GroupRouteGuard({required this.groupId, required this.builder});

  final String groupId;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMember = ref.watch(currentMemberNotifierProvider).member;
    final groupSelectionState = ref.watch(
      groupTimelineGroupSelectionNotifierProvider,
    );
    final canAccessGroup = _hasVerifiedGroupAccess(
      currentMemberId: currentMember?.id,
      groupId: groupId,
      groupSelectionState: groupSelectionState,
    );
    if (!canAccessGroup) {
      final hasCurrentMemberLoadError =
          currentMember != null &&
          groupSelectionState.status ==
              GroupTimelineGroupSelectionStatus.error &&
          groupSelectionState.memberId == currentMember.id;
      if (hasCurrentMemberLoadError) {
        return Material(
          child: _GroupRouteLoadError(
            message: groupSelectionState.message,
            onRetry: () async {
              await ref
                  .read(groupTimelineGroupSelectionNotifierProvider.notifier)
                  .load(currentMember);
            },
          ),
        );
      }
      return const Material(child: Center(child: CircularProgressIndicator()));
    }
    return builder(context);
  }
}

class _GroupRouteLoadError extends StatelessWidget {
  const _GroupRouteLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('再読み込み')),
        ],
      ),
    );
  }
}

bool _hasVerifiedGroupAccess({
  required String? currentMemberId,
  required String groupId,
  required GroupTimelineGroupSelectionState groupSelectionState,
}) {
  return currentMemberId != null &&
      groupSelectionState.status == GroupTimelineGroupSelectionStatus.loaded &&
      groupSelectionState.memberId == currentMemberId &&
      groupSelectionState.groups.any((group) => group.id == groupId);
}
