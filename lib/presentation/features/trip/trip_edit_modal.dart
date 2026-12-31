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
import 'package:memora/presentation/notifiers/trip/trip_edit_notifier.dart';
import 'package:memora/presentation/shared/dialogs/edit_discard_confirm_dialog.dart';

enum TripEditExpandedSection { itinerary, tasks }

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
    final clock = ref.watch(appClockProvider);

    final initialTrip = useMemoized(() {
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

    final session = useMemoized(Object.new);
    final provider = tripEditNotifierProvider(session, initialTrip);
    final editState = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    TripEntryDto currentDraft() => ref.read(provider).draft;

    List<LocationDto> currentLocations() =>
        List<LocationDto>.from(currentDraft().locations ?? const []);

    List<TaskDto> currentTasks() =>
        List<TaskDto>.from(currentDraft().tasks ?? const []);

    List<ItineraryItemDto> currentItineraryItems() =>
        List<ItineraryItemDto>.from(currentDraft().itineraryItems ?? const []);

    void updateDraftTripEntry(TripEntryDto tripEntry) {
      notifier.updateDraft(tripEntry);
      errorMessage.value = null;
    }

    void updateDraftItineraryItems(List<ItineraryItemDto> itineraryItems) {
      updateDraftTripEntry(
        currentDraft().copyWith(
          itineraryItems: List<ItineraryItemDto>.from(itineraryItems),
        ),
      );
    }

    Future<LocationDto> saveTripLocation(LocationDto location) async {
      final getNearbyLocationNameUsecase = ref.read(
        getNearbyLocationNameUsecaseProvider,
      );
      final locationName =
          location.name ??
          await getNearbyLocationNameUsecase.execute(location.coordinate);
      final locationToSave = location.copyWith(name: locationName);
      if (!context.mounted) return locationToSave;
      updateDraftTripEntry(
        currentDraft().copyWith(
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
        currentDraft().copyWith(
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

    void showSection(TripEditExpandedSection section) {
      if (!ref.read(provider).isSaving) expandedSection.value = section;
    }

    Future<void> handleSave() async {
      if (ref.read(provider).isSaving) return;
      errorMessage.value = null;
      final route = ModalRoute.of(context);
      final tripToSave = currentDraft();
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
        final succeeded = await notifier.saveDraft(
          tripToSave.copyWith(
            startDate: selectedStart,
            endDate: selectedEnd,
            locations: currentLocations(),
            tasks: sortedTasks,
            itineraryItems: sortedItineraryItems,
          ),
          onSave,
        );
        if (!context.mounted || route?.isCurrent == false) return;
        if (!succeeded) {
          errorMessage.value = '保存を実行できませんでした。しばらくしてからもう一度お試しください';
          return;
        }
        Navigator.of(context).pop();
      } on ApplicationValidationException catch (e) {
        if (context.mounted) errorMessage.value = e.message;
      } catch (e, stack) {
        logger.e(
          'TripEditModal.handleSave: ${e.toString()}',
          error: e,
          stackTrace: stack,
        );
        if (context.mounted) errorMessage.value = 'エラーが発生しました: $e';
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
            child: ExcludeFocus(
              excluding: editState.isSaving,
              child: IgnorePointer(
                ignoring: editState.isSaving,
                child: TripEditFormView(
                  value: editState.draft,
                  locations: currentLocations(),
                  mapViewBuilder: mapViewBuilder,
                  configuredYear: tripEntry?.year ?? year,
                  clock: clock,
                  onChanged: updateDraftTripEntry,
                  onItineraryManagementRequested: () =>
                      showSection(TripEditExpandedSection.itinerary),
                  onTaskManagementRequested: () =>
                      showSection(TripEditExpandedSection.tasks),
                  onLocationCreated: saveTripLocation,
                  onLocationDeleted: deleteTripLocation,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () async {
                  final current = ref.read(provider);
                  if (!current.isDirty || current.isSaving) {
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
                    Navigator.of(context).pop();
                  }
                },
                child: Text(editState.isSaving ? '閉じる' : 'キャンセル'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: editState.isSaving ? null : handleSave,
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
            tasks: editState.draft.tasks ?? const [],
            groupMembers: groupMembers,
            tripStartDate: editState.draft.startDate,
            onChanged: (tasks) async {
              await notifier.saveTasks(tasks, onSave);
              if (context.mounted) errorMessage.value = null;
            },
            onClose: () => expandedSection.value = null,
          );
        case TripEditExpandedSection.itinerary:
          return ItineraryView(
            clock: clock,
            tripId: tripEntry?.id,
            groupId: groupId,
            tripStartDate: editState.draft.startDate,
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

    final screenSize = MediaQuery.sizeOf(context);
    final isSavingTrip = editState.isSaving && expandedSection.value == null;
    return PopScope(
      canPop: !editState.isDirty || isSavingTrip,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        final shouldClose = await EditDiscardConfirmDialog.show(context);
        if (!context.mounted) {
          return;
        }
        if (shouldClose) {
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        alignment: Alignment.topCenter,
        insetAnimationDuration: Duration.zero,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Material(
          type: MaterialType.card,
          child: Container(
            width: screenSize.width * 0.95,
            height: screenSize.height * 0.8,
            padding: const EdgeInsets.all(24),
            child: buildDialogContent(),
          ),
        ),
      ),
    );
  }
}
