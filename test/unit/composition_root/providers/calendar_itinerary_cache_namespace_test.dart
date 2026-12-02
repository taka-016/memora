import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';

void main() {
  test('旅行を含むキャッシュは旧旅程専用の保存先を再利用しない', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final cache = container.read(sharedCalendarItineraryCacheProvider);

    expect(cache.namespace, isNot('calendar_itineraries_v1'));
  });
}
