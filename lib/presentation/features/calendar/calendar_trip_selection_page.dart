import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/presentation/features/calendar/calendar_itinerary_dialog.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_trip_selection_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/shared/supported_year_range.dart';

class CalendarTripSelectionPage extends ConsumerStatefulWidget {
  const CalendarTripSelectionPage({super.key, required this.date});
  final DateTime date;
  @override
  ConsumerState<CalendarTripSelectionPage> createState() =>
      _CalendarTripSelectionPageState();
}

class _CalendarTripSelectionPageState
    extends ConsumerState<CalendarTripSelectionPage> {
  final _session = Object();
  bool _opening = false;
  @override
  Widget build(BuildContext context) {
    final provider = calendarTripSelectionNotifierProvider(_session);
    final state = ref.watch(provider);
    final groups = ref.watch(calendarGroupSettingsNotifierProvider);
    final visible = groups.effectiveSettings.visibleGroupIds;
    return Scaffold(
      appBar: AppBar(title: const Text('旅程を追加する旅行を選択')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            DropdownMenu<int>(
              key: ValueKey(state.year),
              initialSelection: state.year,
              label: const Text('登録年'),
              selectOnly: true,
              dropdownMenuEntries: [
                for (final year in {
                  for (
                    var year = SupportedYearRange.firstYear;
                    year <= SupportedYearRange.lastYear;
                    year++
                  )
                    year,
                  state.year,
                }.toList()..sort())
                  DropdownMenuEntry(value: year, label: '$year年'),
              ],
              onSelected: _opening
                  ? null
                  : (year) {
                      if (year != null) {
                        ref.read(provider.notifier).selectYear(year);
                      }
                    },
            ),
            const SizedBox(height: 16),
            if (state.isLoading) const LinearProgressIndicator(),
            if (state.error.isNotEmpty) ...[
              Text(state.error),
              TextButton(
                onPressed: () =>
                    ref.read(provider.notifier).selectYear(state.year),
                child: const Text('再試行'),
              ),
            ],
            if (visible.isEmpty) const Text('表示グループを選択してください'),
            if (visible.isNotEmpty &&
                !state.isLoading &&
                state.error.isEmpty &&
                state.trips.isEmpty)
              const Text('この年の旅行はありません'),
            Expanded(
              child: ListView(
                children: [
                  for (final trip in state.trips)
                    ListTile(
                      title: Text(trip.name ?? '名称未設定'),
                      subtitle: Text(
                        groups.groups
                                .where((group) => group.id == trip.groupId)
                                .firstOrNull
                                ?.name ??
                            trip.groupId,
                      ),
                      enabled: !_opening && visible.contains(trip.groupId),
                      onTap: () async {
                        setState(() => _opening = true);
                        final saved = await showCalendarItineraryDialog(
                          context,
                          groupId: trip.groupId,
                          tripId: trip.id,
                          date: widget.date,
                        );
                        if (!context.mounted) return;
                        setState(() => _opening = false);
                        if (saved) Navigator.pop(context, true);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
