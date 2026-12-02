abstract interface class AndroidWidgetCacheStorage {
  Future<void> clear();

  Future<void> updateWidget();
}
