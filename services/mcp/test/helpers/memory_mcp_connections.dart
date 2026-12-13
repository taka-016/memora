import 'package:memora_mcp/mcp_connections.dart';

class MemoryMcpConnections implements McpConnections {
  final _connections = <String, Map<String, Object>>{};

  @override
  Future<void> create(String id, Map<String, Object> fields) async {
    if (_connections.containsKey(id)) throw StateError('接続IDが重複しています。');
    _connections[id] = fields;
  }

  @override
  Future<Map<String, Object>?> update(
    String id,
    Map<String, Object>? Function(Map<String, Object>) change,
  ) async {
    final current = _connections[id];
    if (current == null) return null;
    final updated = change(current);
    if (updated == null) return null;
    return _connections[id] = updated;
  }
}
