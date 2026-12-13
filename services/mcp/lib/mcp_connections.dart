abstract interface class McpConnections {
  Future<void> create(String id, Map<String, Object> fields);

  /// 競合時は最新の接続に対して再評価する。nullを返すと保存しない。
  Future<Map<String, Object>?> update(
    String id,
    Map<String, Object>? Function(Map<String, Object>) change,
  );
}
