import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_form.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';
import 'package:memora/presentation/shared/sheets/bottom_sheet_content_padding.dart';

export 'itinerary_item_edit_form.dart';

class ItineraryItemEditBottomSheet extends StatelessWidget {
  const ItineraryItemEditBottomSheet({
    super.key,
    required this.item,
    required this.groupId,
    this.tripStartDate,
    this.locations = const [],
    this.onLocationCreated,
    this.onLocationUnassigned,
    this.otherLocationIds = const {},
    required this.mapViewBuilder,
    required this.onSaved,
    required this.clock,
  });

  final ItineraryItemDto item;
  final String groupId;
  final DateTime? tripStartDate;
  final List<LocationDto> locations;
  final ItineraryLocationCreated? onLocationCreated;
  final Future<void> Function(LocationDto location)? onLocationUnassigned;
  final Set<String> otherLocationIds;
  final MapViewBuilder? mapViewBuilder;
  final ValueChanged<ItineraryItemDto> onSaved;
  final AppClock clock;

  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('itinerary_edit_bottom_sheet_content_padding'),
    padding: bottomSheetContentPadding(context),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: const Key('itinerary_edit_bottom_sheet_handle'),
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Flexible(
          child: ItineraryItemEditForm(
            item: item,
            groupId: groupId,
            tripStartDate: tripStartDate,
            locations: locations,
            onLocationCreated: onLocationCreated,
            onLocationUnassigned: onLocationUnassigned,
            otherLocationIds: otherLocationIds,
            mapViewBuilder: mapViewBuilder,
            clock: clock,
            onSaved: (item) async {
              onSaved(item);
              return true;
            },
            onClose: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    ),
  );
}
