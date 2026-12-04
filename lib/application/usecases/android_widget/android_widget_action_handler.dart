import 'package:memora/application/services/android_widget_toast_notifier.dart';

typedef ShowAndroidWidgetToast = Future<void> Function(
  AndroidWidgetToastNotification notification,
);

class AndroidWidgetActionHandler {
  const AndroidWidgetActionHandler({
    required this._showToast,
    required this.refreshCalendar,
  });
  final ShowAndroidWidgetToast _showToast;
  final Future<void> Function(DateTime? date, {bool force}) refreshCalendar;
  Future<void> handle(Uri? uri) async {
    if (uri?.host != 'calendarrefresh') return;
    try {
      await refreshCalendar(
        DateTime.tryParse(uri!.queryParameters['date'] ?? ''),
        force: uri.queryParameters['force'] == 'true',
      );
    } catch (_) {
      try {
        await _showToast(
          const AndroidWidgetToastNotification.error('更新に失敗しました'),
        );
      } catch (_) {}
    }
  }
}
