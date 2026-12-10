class MapOperationController {
  bool _isRunning = false;

  Future<void> run(Future<void> Function() execute) async {
    if (_isRunning) return;

    _isRunning = true;
    try {
      await execute();
    } finally {
      _isRunning = false;
    }
  }
}
