import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/presentation/features/map/map_operation_controller.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  test('地図の操作中は次の操作を開始せず失敗後は再試行できる', () async {
    final controller = MapOperationController();
    final pending = Completer<void>();
    final running = controller.run(() => pending.future);

    await controller.run(() async => fail('進行中に別の操作を開始した'));

    final failure = expectLater(running, throwsA(isA<TestException>()));
    pending.completeError(TestException('地図の操作に失敗しました'));
    await failure;

    var retried = false;
    await controller.run(() async {
      retried = true;
    });
    expect(retried, isTrue);
  });
}
