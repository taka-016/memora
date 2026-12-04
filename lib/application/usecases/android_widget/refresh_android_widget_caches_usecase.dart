enum AndroidWidgetKind { calendar }

class RefreshAndroidWidgetCachesUsecase {
  const RefreshAndroidWidgetCachesUsecase({
    required this.loadInstalledKinds,
    required this.refreshCalendar,
  });
  final Future<Set<AndroidWidgetKind>> Function() loadInstalledKinds;
  final Future<void> Function() refreshCalendar;
  Future<void> execute({
    Set<AndroidWidgetKind> kinds = const {AndroidWidgetKind.calendar},
  }) async {
    if ((await loadInstalledKinds()).intersection(kinds).isEmpty) return;
    await refreshCalendar();
  }
}
