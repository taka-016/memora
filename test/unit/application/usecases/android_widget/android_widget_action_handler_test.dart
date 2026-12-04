import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/services/android_widget_toast_notifier.dart';
import 'package:memora/application/usecases/android_widget/android_widget_action_handler.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  test('カレンダーの更新要求の日付と強制取得指定を渡し失敗時に案内する', () async {
    var failed = false;
    final notifications = <AndroidWidgetToastNotification>[];
    final handler = AndroidWidgetActionHandler(
      showToast: (notice) async {
        notifications.add(notice);
      },
      refreshCalendar: (date, {force = false}) async {
        expect(date, DateTime(2026, 12, 2));
        expect(force, isTrue);
        if (failed) throw TestException('更新失敗');
      },
    );
    final uri = Uri.parse(
      'memoraWidget://calendarrefresh?date=2026-12-02&force=true',
    );
    await handler.handle(uri);
    expect(notifications, isEmpty);
    failed = true;
    await handler.handle(uri);
    expect(notifications, hasLength(1));
  });
}
