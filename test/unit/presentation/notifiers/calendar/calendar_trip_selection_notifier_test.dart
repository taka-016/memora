import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/usecases/trip/get_trip_entries_usecase.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_trip_selection_notifier.dart';

import '../../../../helpers/calendar_group_settings_test_support.dart';
import 'calendar_trip_selection_notifier_test.mocks.dart';

@GenerateNiceMocks([MockSpec<GetTripEntriesUsecase>()])
void main() {
  test('実際の現在年から表示グループの旅行を取得し古い年の遅着で上書きしない', () async {
    final get = MockGetTripEntriesUsecase();
    final older = Completer<List<TripEntryDto>>();
    when(get.execute('g1', 2026)).thenAnswer((_) => older.future);
    when(get.execute('g1', 2027)).thenAnswer(
      (_) async => const [
        TripEntryDto(id: 'new', groupId: 'g1', year: 2027, name: '来年の旅行'),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        appClockProvider.overrideWithValue(
          FixedAppClock(DateTime(2026, 12, 2)),
        ),
        getTripEntriesUsecaseProvider.overrideWithValue(get),
        calendarGroupSettingsNotifierProvider.overrideWith(
          TestCalendarGroupSettingsNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    final provider = calendarTripSelectionNotifierProvider(Object());
    container.listen(provider, (_, _) {});
    await container.pump();
    expect(container.read(provider).year, 2026);
    await container.read(provider.notifier).selectYear(2027);
    older.complete(const [TripEntryDto(id: 'old', groupId: 'g1', year: 2026)]);
    await container.pump();
    expect(container.read(provider).trips.single.id, 'new');
    verifyNever(get.execute('g2', any));
  });
}
