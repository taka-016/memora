import 'dart:async';

import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_bottom_sheet.dart';
import 'package:memora/presentation/features/trip/itinerary_list.dart';
import 'package:uuid/uuid.dart';

class ItineraryView extends HookWidget {
  const ItineraryView({
    super.key,
    required this.tripId,
    this.groupId = '',
    this.tripStartDate,
    required this.items,
    required this.clock,
    this.locations = const [],
    this.onLocationCreated,
    this.onLocationDeleted,
    required this.mapViewBuilder,
    required this.onChanged,
    this.onClose,
  });

  final AppClock clock;
  final String? tripId;
  final String groupId;
  final DateTime? tripStartDate;
  final List<ItineraryItemDto> items;
  final List<LocationDto> locations;
  final ItineraryLocationCreated? onLocationCreated;
  final Future<void> Function(LocationDto location)? onLocationDeleted;
  final MapViewBuilder? mapViewBuilder;
  final FutureOr<void> Function(List<ItineraryItemDto>) onChanged;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController();
    final itemsState = useState<List<ItineraryItemDto>>(
      sortItineraryItems(items),
    );
    final collapsedDateGroupKeys = useState<Set<String>>({});
    final errorMessage = useState<String?>(null);

    final isSaving = useState(false);

    useEffect(() {
      itemsState.value = sortItineraryItems(items);
      return null;
    }, [items]);

    Future<bool> notifyChange(
      List<ItineraryItemDto> updated, {
      bool editingItem = false,
    }) async {
      if (!context.mounted || isSaving.value) return false;
      isSaving.value = true;
      errorMessage.value = null;
      try {
        final sorted = sortItineraryItems(updated);
        await onChanged(sorted);
        if (!context.mounted) return false;
        itemsState.value = sorted;
        return true;
      } on ApplicationValidationException catch (error) {
        if (editingItem) rethrow;
        if (context.mounted) errorMessage.value = error.message;
        return false;
      } catch (error, stackTrace) {
        logger.e('旅程の保存に失敗しました', error: error, stackTrace: stackTrace);
        const message = '旅程の保存に失敗しました。旅行を開き直して再試行してください';
        if (editingItem) throw const ApplicationValidationException(message);
        if (context.mounted) errorMessage.value = message;
        return false;
      } finally {
        if (context.mounted) isSaving.value = false;
      }
    }

    Future<void> addItem() async {
      final result = buildItineraryItemFromInput(
        id: const Uuid().v7(),
        tripId: tripId ?? '',
        nameInput: nameController.text,
        startDate: null,
        startTime: null,
        endDate: null,
        endTime: null,
        memoInput: '',
      );
      if (result.errorMessage != null) {
        errorMessage.value = result.errorMessage;
        return;
      }
      final item = result.item;
      if (item == null) {
        return;
      }
      if (await notifyChange([...itemsState.value, item]) && context.mounted) {
        nameController.clear();
      }
    }

    Future<void> deleteItem(ItineraryItemDto item) async {
      await notifyChange(
        itemsState.value.where((current) => current.id != item.id).toList(),
      );
    }

    void toggleDateGroup(String groupKey) {
      final next = Set<String>.from(collapsedDateGroupKeys.value);
      if (next.contains(groupKey)) {
        next.remove(groupKey);
      } else {
        next.add(groupKey);
      }
      collapsedDateGroupKeys.value = next;
    }

    LocationDto? itemLocation(ItineraryItemDto item) =>
        findLocationById(locations, item.locationId) ?? item.location;

    Future<void> showEditBottomSheet(ItineraryItemDto item) async {
      if (isSaving.value) return;
      await showModalBottomSheet<void>(
        context: context,
        enableDrag: false,
        showDragHandle: false,
        isScrollControlled: true,
        builder: (context) {
          return ItineraryItemEditBottomSheet(
            clock: clock,
            key: const Key('itinerary_edit_bottom_sheet'),
            item: item.copyWith(location: itemLocation(item)),
            groupId: groupId,
            tripStartDate: tripStartDate,
            locations: locations,
            onLocationCreated: onLocationCreated,
            onLocationUnassigned: onLocationDeleted,
            otherLocationIds: itemsState.value
                .where((current) => current.id != item.id)
                .map((current) => current.locationId)
                .whereType<String>()
                .toSet(),
            mapViewBuilder: mapViewBuilder,
            onSaved: (updatedItem) async {
              final previousLocation = itemLocation(item);
              final updated = List<ItineraryItemDto>.from(itemsState.value);
              final index = updated.indexWhere(
                (current) => current.id == updatedItem.id,
              );
              if (index == -1) return false;
              updated[index] = updatedItem;
              if (!await notifyChange(updated, editingItem: true)) return false;
              if (previousLocation != null &&
                  previousLocation.id != updatedItem.locationId) {
                final isUsedByOtherItem = updated.any(
                  (current) => current.locationId == previousLocation.id,
                );
                if (!isUsedByOtherItem) {
                  await onLocationDeleted?.call(previousLocation);
                }
              }
              return true;
            },
          );
        },
      );
    }

    Widget buildHeader() {
      return Row(
        children: [
          const Text(
            '旅程',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          IconButton(
            onPressed: isSaving.value
                ? null
                : () {
                    if (onClose != null) {
                      onClose!();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
            icon: const Icon(Icons.close),
          ),
        ],
      );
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

    String timeLabel(ItineraryItemDto item) {
      return formatDateTimeRange(item);
    }

    List<String> subtitleParts(ItineraryItemDto item) {
      final locationName = itemLocation(item)?.name;
      return <String>[
        if (locationName?.isNotEmpty == true) locationName!,
        if (item.memo?.isNotEmpty == true) item.memo!,
      ];
    }

    return Column(
      key: const Key('itinerary_view_root'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildHeader(),
        const SizedBox(height: 12),
        buildErrorBanner(),
        if (errorMessage.value != null) const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('itinerary_name_field'),
                controller: nameController,
                enabled: !isSaving.value,
                decoration: const InputDecoration(
                  labelText: '項目名',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: isSaving.value ? null : addItem,
              child: const Text('作成'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: IgnorePointer(
            ignoring: isSaving.value,
            child: ItineraryList(
              items: itemsState.value,
              collapsedDateGroupKeys: collapsedDateGroupKeys.value,
              timeLabelBuilder: timeLabel,
              subtitleBuilder: subtitleParts,
              onToggleDateGroup: toggleDateGroup,
              onTapItem: (item) => showEditBottomSheet(item),
              onDeleteItem: deleteItem,
            ),
          ),
        ),
      ],
    );
  }
}

List<ItineraryItemDto> sortItineraryItems(List<ItineraryItemDto> items) {
  return List<ItineraryItemDto>.from(items)..sort(compareItineraryItems);
}

int compareItineraryItems(ItineraryItemDto a, ItineraryItemDto b) {
  final startCompare = compareNullableDateTime(
    a.startDateTime,
    b.startDateTime,
  );
  if (startCompare != 0) {
    return startCompare;
  }

  final endCompare = compareNullableDateTime(a.endDateTime, b.endDateTime);
  if (endCompare != 0) {
    return endCompare;
  }

  return a.name.compareTo(b.name);
}

int compareNullableDateTime(DateTime? a, DateTime? b) {
  if (a == null && b == null) {
    return 0;
  }
  if (a == null) {
    return 1;
  }
  if (b == null) {
    return -1;
  }
  return a.compareTo(b);
}

String formatDateTimeLabel(DateTime dateTime) {
  return [
    dateTime.month.toString().padLeft(2, '0'),
    '/',
    dateTime.day.toString().padLeft(2, '0'),
    ' ',
    dateTime.hour.toString().padLeft(2, '0'),
    ':',
    dateTime.minute.toString().padLeft(2, '0'),
  ].join();
}

String formatTimeLabel(DateTime dateTime) {
  return [
    dateTime.hour.toString().padLeft(2, '0'),
    ':',
    dateTime.minute.toString().padLeft(2, '0'),
  ].join();
}

bool isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatDateTimeRange(ItineraryItemDto item) {
  if (item.displayStart != null && item.displayEnd != null) {
    final startDateTime = item.displayStart!;
    final endDateTime = item.displayEnd!;
    final endLabel = isSameDate(startDateTime, endDateTime)
        ? formatTimeLabel(endDateTime)
        : formatDateTimeLabel(endDateTime);
    return '${formatTimeLabel(startDateTime)} - $endLabel';
  }
  if (item.displayStart != null) {
    return formatTimeLabel(item.displayStart!);
  }
  if (item.displayEnd != null) {
    return '終了: ${formatDateTimeLabel(item.displayEnd!)}';
  }
  return '';
}
