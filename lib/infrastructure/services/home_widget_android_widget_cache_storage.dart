import 'package:memora/application/services/android_widget_cache_storage.dart';
import 'package:memora/infrastructure/services/home_widget_calendar_cache_storage.dart';

class HomeWidgetAndroidWidgetCacheStorage implements AndroidWidgetCacheStorage {
  const HomeWidgetAndroidWidgetCacheStorage();
  static const lastUpdatedAtKey = 'memora_widget_last_updated_at';
  @override
  Future<void> clear() => const HomeWidgetCalendarCacheStorage().clear();
  @override
  Future<void> updateWidget() =>
      const HomeWidgetCalendarCacheStorage().update();
}
