import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/features/trip/itinerary_view.dart';
import 'package:memora/presentation/features/trip/task_view.dart';
import 'package:memora/presentation/features/trip/trip_edit_form_view.dart';
import 'package:memora/presentation/notifiers/shared/edit_state_notifier.dart';
import 'package:memora/presentation/shared/dialogs/edit_discard_confirm_dialog.dart';

enum TripEditExpandedSection { itinerary, tasks }

typedef TripEditSave = Future<bool> Function(TripEntryDto tripEntry);

class TripEditModal extends HookConsumerWidget {
  const TripEditModal({
    super.key,
    required this.groupId,
    required this.groupMembers,
    this.tripEntry,
    required this.onSave,
    this.mapViewBuilder,
    this.year,
    this.initialDate,
  });

  final String groupId;
  final List<GroupMemberDto> groupMembers;
  final TripEntryDto? tripEntry;
  final TripEditSave onSave;
  final MapViewBuilder? mapViewBuilder;
  final int? year;
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapViewBuilder =
        (this.mapViewBuilder ??
        ref.watch<MapViewBuilder>(mapViewBuilderProvider));
    final errorMessage = useState<String?>(null);
    final expandedSection = useState<TripEditExpandedSection?>(null);
    final editStateNotifier = ref.read(editStateNotifierProvider.notifier);
    final editState = ref.watch(editStateNotifierProvider);
    final clock = ref.watch(appClockProvider);

    final initialTripForComparison = useMemoized(() {
      final existingTripEntry = tripEntry;
      final tripYearValue = existingTripEntry?.year ?? year ?? clock.now().year;
      return TripEntryDto(
        version: tripEntry?.version,
        id: tripEntry?.id ?? '',
        groupId: groupId,
        year: tripYearValue,
        name: tripEntry?.name,
        startDate: existingTripEntry == null
            ? initialDate
            : existingTripEntry.startDate,
        endDate: existingTripEntry == null
            ? initialDate
            : existingTripEntry.endDate,
        memo: tripEntry?.memo ?? '',
        locations: List<LocationDto>.from(tripEntry?.locations ?? const []),
        tasks: List<TaskDto>.from(tripEntry?.tasks ?? const []),
        itineraryItems: List<ItineraryItemDto>.from(
          tripEntry?.itineraryItems ?? const [],
        ),
      );
    }, [groupId, tripEntry, year, initialDate, clock]);

    final savedTripEntry = useState(initialTripForComparison);
    final draftTripEntry = useState(initialTripForComparison);
    final isSaving = useState(false);

    List<LocationDto> currentLocations() =>
        List<LocationDto>.from(draftTripEntry.value.locations ?? const []);

    List<TaskDto> currentTasks() =>
        List<TaskDto>.from(draftTripEntry.value.tasks ?? const []);

    List<ItineraryItemDto> currentItineraryItems() =>
        List<ItineraryItemDto>.from(
          draftTripEntry.value.itineraryItems ?? const [],
        );

    void updateDraftTripEntry(TripEntryDto tripEntry) {
      draftTripEntry.value = tripEntry;
      errorMessage.value = null;
    }

    void updateDraftItineraryItems(List<ItineraryItemDto> itineraryItems) {
      updateDraftTripEntry(
        draftTripEntry.value.copyWith(
          itineraryItems: List<ItineraryItemDto>.from(itineraryItems),
        ),
      );
    }

    Future<void> saveTasks(List<TaskDto> tasks) async {
      final saved = savedTripEntry.value;
      if (saved.id.isEmpty) {
        updateDraftTripEntry(draftTripEntry.value.copyWith(tasks: tasks));
        return;
      }

      isSaving.value = true;
      try {
        final updated = saved.copyWith(tasks: tasks);
        if (!await onSave(updated)) {
          throw const ApplicationValidationException(
            'タスクの保存を実行できませんでした。もう一度お試しください',
          );
        }
        if (!context.mounted) return;
        final version = updated.version;
        savedTripEntry.value = updated.copyWith(
          version: version == null ? null : version + 1,
        );
        updateDraftTripEntry(
          draftTripEntry.value.copyWith(
            tasks: tasks,
            version: savedTripEntry.value.version,
          ),
        );
      } finally {
        if (context.mounted) isSaving.value = false;
      }
    }

    Future<LocationDto> saveTripLocation(LocationDto location) async {
      final getNearbyLocationNameUsecase = ref.read(
        getNearbyLocationNameUsecaseProvider,
      );
      final locationName =
          location.name ??
          await getNearbyLocationNameUsecase.execute(location.coordinate);
      final locationToSave = location.copyWith(name: locationName);
      updateDraftTripEntry(
        draftTripEntry.value.copyWith(
          locations: [
            ...currentLocations().where((current) => current.id != location.id),
            locationToSave,
          ],
        ),
      );
      return locationToSave;
    }

    Future<void> deleteTripLocation(LocationDto location) async {
      updateDraftTripEntry(
        draftTripEntry.value.copyWith(
          locations: currentLocations()
              .where((current) => current.id != location.id)
              .toList(),
          itineraryItems: currentItineraryItems()
              .map(
                (item) => item.locationId == location.id
                    ? item.copyWith(locationId: null, location: null)
                    : item,
              )
              .toList(),
        ),
      );
    }

    void updateDirtyState() {
      final isDirty = draftTripEntry.value != savedTripEntry.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        editStateNotifier.setDirty(isDirty);
      });
    }

    useEffect(() {
      updateDirtyState();
      return null;
    }, [draftTripEntry.value, savedTripEntry.value]);

    void showTaskView() {
      expandedSection.value = TripEditExpandedSection.tasks;
    }

    void showItineraryView() {
      expandedSection.value = TripEditExpandedSection.itinerary;
    }

    Future<void> handleSave() async {
      errorMessage.value = null;
      final tripToSave = draftTripEntry.value;
      final selectedStart = tripToSave.startDate;
      final selectedEnd = tripToSave.endDate;
      final tripYearValue = tripEntry?.year ?? year ?? clock.now().year;

      if (selectedStart != null &&
          selectedEnd != null &&
          selectedStart.isAfter(selectedEnd)) {
        errorMessage.value = '開始日は終了日より前の日付を選択してください';
        return;
      }

      if (selectedStart != null && selectedStart.year != tripYearValue) {
        errorMessage.value = '開始日は$tripYearValue年の日付を選択してください';
        return;
      }

      try {
        final sortedTasks = currentTasks()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        final sortedItineraryItems = sortItineraryItems(
          currentItineraryItems(),
        );
        final succeeded = await onSave(
          tripToSave.copyWith(
            startDate: selectedStart,
            endDate: selectedEnd,
            locations: currentLocations(),
            tasks: sortedTasks,
            itineraryItems: sortedItineraryItems,
          ),
        );
        if (!succeeded) {
          errorMessage.value = '保存を実行できませんでした。しばらくしてからもう一度お試しください';
          return;
        }
        editStateNotifier.reset();
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      } on ApplicationValidationException catch (e) {
        errorMessage.value = e.message;
      } catch (e, stack) {
        logger.e(
          'TripEditModal.handleSave: ${e.toString()}',
          error: e,
          stackTrace: stack,
        );
        errorMessage.value = 'エラーが発生しました: $e';
      }
    }

    Widget buildErrorBanner() {
      if (errorMessage.value == null) {
        return const SizedBox.shrink();
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Theme.of(context).colorScheme.error),
        ),
        child: Text(
          errorMessage.value!,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
            fontSize: 14,
          ),
        ),
      );
    }

    Widget buildNormalLayout() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tripEntry != null ? '旅行編集' : '旅行新規作成',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          buildErrorBanner(),
          const SizedBox(height: 16),
          Expanded(
            child: TripEditFormView(
              value: draftTripEntry.value,
              locations: currentLocations(),
              mapViewBuilder: mapViewBuilder,
              configuredYear: tripEntry?.year ?? year,
              clock: clock,
              onChanged: updateDraftTripEntry,
              onItineraryManagementRequested: showItineraryView,
              onTaskManagementRequested: showTaskView,
              onLocationCreated: saveTripLocation,
              onLocationDeleted: deleteTripLocation,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () async {
                  if (!editState.isDirty) {
                    editStateNotifier.reset();
                    Navigator.of(context).pop();
                    return;
                  }

                  final shouldClose = await EditDiscardConfirmDialog.show(
                    context,
                  );
                  if (!context.mounted) {
                    return;
                  }

                  if (shouldClose) {
                    editStateNotifier.reset();
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('キャンセル'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: handleSave,
                child: Text(tripEntry != null ? '更新' : '作成'),
              ),
            ],
          ),
        ],
      );
    }

    Widget buildDialogContent() {
      switch (expandedSection.value) {
        case TripEditExpandedSection.tasks:
          return TaskView(
            tripId: tripEntry?.id,
            tasks: draftTripEntry.value.tasks ?? const [],
            groupMembers: groupMembers,
            tripStartDate: draftTripEntry.value.startDate,
            onChanged: saveTasks,
            onClose: () => expandedSection.value = null,
          );
        case TripEditExpandedSection.itinerary:
          return ItineraryView(
            clock: clock,
            tripId: tripEntry?.id,
            groupId: groupId,
            tripStartDate: draftTripEntry.value.startDate,
            items: currentItineraryItems(),
            locations: currentLocations(),
            onLocationCreated: saveTripLocation,
            onLocationDeleted: deleteTripLocation,
            mapViewBuilder: mapViewBuilder,
            onChanged: updateDraftItineraryItems,
            onClose: () => expandedSection.value = null,
          );
        case null:
          return buildNormalLayout();
      }
    }

    return PopScope(
      canPop: !isSaving.value && !editState.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          editStateNotifier.reset();
          return;
        }
        if (isSaving.value) return;
        final shouldClose = await EditDiscardConfirmDialog.show(context);
        if (!context.mounted) {
          return;
        }
        if (shouldClose) {
          editStateNotifier.reset();
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Material(
          type: MaterialType.card,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.95,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(24),
            child: buildDialogContent(),
          ),
        ),
      ),
    );
  }
}
