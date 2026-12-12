import 'dart:io';

import 'dvc_available_points.dart';
import 'mcp_endpoint.dart';
import 'oauth_endpoint.dart';

class MemoraServer {
  MemoraServer({
    required OAuthEndpoint oauth,
    required Future<Map<String, String>> Function(String uid) loadGroups,
    required Future<DvcPointData> Function(String groupId) loadDvcData,
  }) : _oauth = oauth,
       _mcp = McpEndpoint(
         resource: oauth.issuer.resolve('/mcp'),
         verifyToken: oauth.verifyToken,
         tool: DvcAvailablePoints(loadGroups, loadDvcData),
       );

  final OAuthEndpoint _oauth;
  final McpEndpoint _mcp;

  Future<void> handle(HttpRequest request) {
    if (request.uri.path == '/mcp') return _mcp.handle(request);
    return _oauth.handle(request);
  }
}
