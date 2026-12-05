import 'package:memora/application/models/app_capabilities.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/presentation/app/application_unavailable_page.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/presentation/features/map/map_pin_bottom_sheet.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/notifiers/map/map_notifier.dart';
import 'package:memora/presentation/shared/group_selection/group_selection_list.dart';

class MapScreen extends HookConsumerWidget {
  final MapViewBuilder? mapViewBuilder;

  const MapScreen({super.key, this.mapViewBuilder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref
        .watch(appCapabilitiesProvider)
        .availability(AppFeature.maps);
    if (!availability.isAvailable) {
      return ApplicationUnavailablePage(reason: availability.reason!);
    }
    final mapViewBuilder =
        this.mapViewBuilder ??
        ref.watch<MapViewBuilder>(mapViewBuilderProvider);
    final currentMember = ref.watch(currentMemberNotifierProvider).member;
    if (currentMember == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final provider = mapNotifierProvider(currentMember);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final selectedGroup = state.selectedGroup;
    final isMapOperationInProgressRef = useRef(false);

    Future<void> runExclusiveMapOperation(
      Future<void> Function() execute,
    ) async {
      if (isMapOperationInProgressRef.value) {
        return;
      }
      isMapOperationInProgressRef.value = true;
      try {
        await execute();
      } finally {
        isMapOperationInProgressRef.value = false;
      }
    }

    void handleGroupSelected(GroupDto group) {
      if (!isMapOperationInProgressRef.value) notifier.selectGroup(group);
    }

    void handleGroupsRetry() {
      unawaited(runExclusiveMapOperation(notifier.loadGroups));
    }

    void handleGroupDataRetry() {
      if (!isMapOperationInProgressRef.value) {
        unawaited(notifier.retryGroupData());
      }
    }

    if (selectedGroup == null) {
      return GroupSelectionView(
        key: const Key('map_group_list'),
        groups: state.groupsStatus == MapLoadStatus.success
            ? state.groups
            : null,
        errorMessage: state.groupsStatus == MapLoadStatus.error
            ? 'エラーが発生しました'
            : null,
        onGroupSelected: handleGroupSelected,
        onRetry: handleGroupsRetry,
      );
    }

    Future<void> handleTripTapped(TripEntryDto trip) async {
      if (ref.read(provider).isGroupDataLoading) return;
      await runExclusiveMapOperation(() async {
        final TripEntryDto? currentTrip;
        try {
          currentTrip = await ref
              .read(getTripEntryByIdUsecaseProvider)
              .execute(trip.id);
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('旅行情報の取得に失敗しました')));
          }
          return;
        }
        if (!context.mounted) {
          return;
        }
        final loadedTrip = currentTrip;
        if (loadedTrip == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('指定された旅行が見つかりませんでした')));
          return;
        }
        final currentState = ref.read(provider);
        final group = currentState.groups
            .where((item) => item.id == loadedTrip.groupId)
            .firstOrNull;
        if (group == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('指定された旅行が見つかりませんでした')));
          return;
        }

        await showDialog<void>(
          barrierDismissible: false,
          context: context,
          builder: (dialogContext) => TripEditModal(
            groupId: loadedTrip.groupId,
            groupMembers: group.members,
            tripEntry: loadedTrip,
            year: loadedTrip.year,
            mapViewBuilder: mapViewBuilder,
            onSave: (updatedTrip) async {
              await ref
                  .read(tripEntryMutationCoordinatorProvider)
                  .updateTripEntry(updatedTrip);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('旅行を更新しました')));
              }
              return true;
            },
          ),
        );
      });
    }

    final mapView = KeyedSubtree(
      key: ValueKey(selectedGroup.id),
      child: mapViewBuilder.createMapView(
        locations: state.locations,
        viewport: MapViewport(
          initialCamera: state.initialCamera,
          boundsRetry: state.boundsRetry,
          emptyOverlay: state.locationsStatus == MapLoadStatus.success
              ? const _NoVisitLocationsMessage()
              : null,
          onPinHidden: () => notifier.closePin(selectedGroup.id),
          onCameraMoveStarted: () => notifier.cameraMoving(selectedGroup.id),
          onVisibleRegionChanged: (camera, bounds) => unawaited(
            notifier.showViewport(selectedGroup.id, camera, bounds),
          ),
          onVisibleRegionError: () =>
              notifier.visibleRegionFailed(selectedGroup.id),
        ),
        onLocationTapped: (location) =>
            unawaited(notifier.selectPin(selectedGroup.id, location)),
        topLeadingOverlay: _MapToolbar(
          groups: state.groups,
          selectedGroup: selectedGroup,
          onGroupSelected: handleGroupSelected,
          isLoading: state.isGroupDataLoading,
          onReload: handleGroupDataRetry,
        ),
        locationDetailBuilder:
            (location, onClose, {onPreviousLocation, onNextLocation}) {
              final selected = state.selectedPin;
              if (selected == null) return const SizedBox.shrink();
              return MapPinBottomSheet(
                location: selected,
                trips: state.trips,
                tripsStatus: state.tripsStatus,
                onRetry: () => unawaited(notifier.retryPinTrips()),
                onTripTapped: handleTripTapped,
                onClose: () {
                  notifier.closePin(selectedGroup.id);
                  onClose();
                },
                onPreviousLocation: onPreviousLocation,
                onNextLocation: onNextLocation,
              );
            },
        locationDetailBottomSheetHeight: MapPinBottomSheet.height,
        isReadOnly: true,
      ),
    );

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: Stack(
        children: [
          mapView,
          if (state.isGroupDataLoading)
            const Center(child: CircularProgressIndicator())
          else if (state.locationsStatus == MapLoadStatus.error)
            const _MapDataLoadErrorMessage(),
        ],
      ),
    );
  }
}

class _MapToolbar extends StatelessWidget {
  const _MapToolbar({
    required this.groups,
    required this.selectedGroup,
    required this.onGroupSelected,
    required this.isLoading,
    required this.onReload,
  });

  final List<GroupDto> groups;
  final GroupDto selectedGroup;
  final ValueChanged<GroupDto> onGroupSelected;
  final bool isLoading;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _MapGroupSelector(
          groups: groups,
          selectedGroup: selectedGroup,
          onSelected: onGroupSelected,
        ),
        const Spacer(),
        _MapReloadButton(isLoading: isLoading, onReload: onReload),
      ],
    );
  }
}

class _MapReloadButton extends StatelessWidget {
  const _MapReloadButton({required this.isLoading, required this.onReload});

  final bool isLoading;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      key: const Key('map_reload_button'),
      tooltip: '再読み込み',
      onPressed: isLoading ? null : onReload,
      icon: const Icon(Icons.refresh),
    );
  }
}

class _MapGroupSelector extends StatelessWidget {
  const _MapGroupSelector({
    required this.groups,
    required this.selectedGroup,
    required this.onSelected,
  });

  final List<GroupDto> groups;
  final GroupDto selectedGroup;
  final ValueChanged<GroupDto> onSelected;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: PopupMenuButton<String>(
        key: const Key('map_group_selector'),
        tooltip: '表示するグループを選択',
        initialValue: selectedGroup.id,
        onSelected: (groupId) {
          onSelected(groups.firstWhere((group) => group.id == groupId));
        },
        itemBuilder: (context) {
          return [
            for (final group in groups)
              PopupMenuItem<String>(
                value: group.id,
                child: Text(group.name, overflow: TextOverflow.ellipsis),
              ),
          ];
        },
        child: Chip(
          visualDensity: VisualDensity.compact,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  selectedGroup.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoVisitLocationsMessage extends StatelessWidget {
  const _NoVisitLocationsMessage();

  @override
  Widget build(BuildContext context) {
    return const Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('この表示範囲には訪問場所がありません'),
          ),
        ),
      ),
    );
  }
}

class _MapDataLoadErrorMessage extends StatelessWidget {
  const _MapDataLoadErrorMessage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Card(
        key: Key('map_data_load_error'),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('訪問場所の取得に失敗しました'),
        ),
      ),
    );
  }
}
