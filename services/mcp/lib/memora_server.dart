import 'dart:io';

import 'dvc_available_points.dart';
import 'mcp_endpoint.dart';
import 'oauth_endpoint.dart';

class MemoraServer {
  MemoraServer({
    required OAuthEndpoint oauth,
    required Future<bool> Function(String uid, String groupId) canReadGroup,
    required Future<DvcPointData> Function(String groupId) loadDvcData,
  }) : _oauth = oauth,
       _mcp = McpEndpoint(
         resource: oauth.issuer.resolve('/mcp'),
         verifyToken: oauth.verifyToken,
         tool: DvcAvailablePoints((uid, groupId) async {
           if (!await canReadGroup(uid, groupId)) return null;
           return loadDvcData(groupId);
         }),
       );

  final OAuthEndpoint _oauth;
  final McpEndpoint _mcp;

  Future<void> handle(HttpRequest request) {
    if (request.uri.path == '/mcp') return _mcp.handle(request);
    return _oauth.handle(request);
  }
}
