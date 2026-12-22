import 'dart:io';

import 'calendar_events.dart';
import 'dvc_available_points.dart';
import 'mcp_endpoint.dart';
import 'oauth_endpoint.dart';

class MemoraServer {
  MemoraServer({
    required OAuthEndpoint oauth,
    required Future<Map<String, String>> Function(String uid) loadGroups,
    required Future<DvcPointData> Function(String groupId) loadDvcData,
    CalendarLoader? loadCalendar,
  }) : _oauth = oauth,
       _mcp = McpEndpoint(
         resource: oauth.issuer.resolve('/mcp'),
         verifyToken: oauth.verifyToken,
         tool: DvcAvailablePoints(loadGroups, loadDvcData),
         calendar: loadCalendar == null
             ? null
             : CalendarEvents(loadGroups, loadCalendar),
       );

  final OAuthEndpoint _oauth;
  final McpEndpoint _mcp;

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      try {
        final handler = request.uri.path == '/mcp'
            ? _mcp.handle
            : _oauth.handle;
        await handler(request);
      } catch (error) {
        final status = error is HttpException || error is FormatException
            ? HttpStatus.badRequest
            : HttpStatus.internalServerError;
        stderr.writeln('リクエスト処理失敗 HTTP $status (${error.runtimeType})');
        response.statusCode = status;
      } finally {
        await response.close();
      }
    } catch (error) {
      stderr.writeln('応答の送信失敗 (${error.runtimeType})');
    }
  }
}
