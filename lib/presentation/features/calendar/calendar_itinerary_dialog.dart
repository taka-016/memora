import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_form.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_itinerary_editor_notifier.dart';

Future<bool> showCalendarItineraryDialog(
  BuildContext context, {
  required String groupId,
  required String tripId,
  required DateTime date,
  String? itemId,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CalendarItineraryDialog(
        groupId: groupId,
        tripId: tripId,
        itemId: itemId,
        date: date,
      ),
    ) ??
    false;

class CalendarItineraryDialog extends ConsumerWidget {
  const CalendarItineraryDialog({
    super.key,
    required this.groupId,
    required this.tripId,
    required this.date,
    this.itemId,
  });
  final String groupId;
  final String tripId;
  final String? itemId;
  final DateTime date;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = calendarItineraryEditorNotifierProvider(
      groupId,
      tripId,
      itemId,
      date,
    );
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    return PopScope(
      canPop: !state.isSaving,
      child: Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(
              onPressed: state.isSaving
                  ? null
                  : () => Navigator.maybePop(context, false),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    itemId == null ? '旅程を追加' : '旅程を編集',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (state.trip != null)
                    Text('保存先: ${state.trip!.name ?? '名称未設定'}'),
                  const SizedBox(height: 16),
                  if (state.isLoading) const LinearProgressIndicator(),
                  if (!state.isLoading && state.item == null) ...[
                    Text(state.error),
                    TextButton(
                      onPressed: notifier.load,
                      child: const Text('再試行'),
                    ),
                  ],
                  if (state.item != null)
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: state.isSaving,
                        child: ItineraryItemEditForm(
                          key: ValueKey(state.item!.id),
                          item: state.item!,
                          groupId: groupId,
                          tripStartDate: state.trip?.startDate,
                          locations: state.locations,
                          otherLocationIds: {
                            for (final item in state.trip!.itineraryItems ?? [])
                              if (item.id != state.item!.id &&
                                  item.locationId != null)
                                item.locationId!,
                          },
                          onLocationCreated: notifier.upsertLocation,
                          onLocationUnassigned: notifier.unassignLocation,
                          mapViewBuilder: ref.watch(mapViewBuilderProvider),
                          clock: ref.watch(appClockProvider),
                          requireDateTimes: true,
                          confirmDiscard: true,
                          isCreating: itemId == null,
                          isSaving: state.isSaving,
                          saveError: state.error,
                          onSaved: notifier.save,
                          onClose: () => Navigator.pop(context, true),
                          onCancelled: () => Navigator.pop(context, false),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
