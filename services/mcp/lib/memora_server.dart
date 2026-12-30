import 'dart:io';

import 'package:memora_core/application/queries/shopping_list_query_service.dart';

import 'calendar_events.dart';
import 'dvc_available_points.dart';
import 'mcp_endpoint.dart';
import 'oauth_endpoint.dart';
import 'shopping_list.dart';
import 'trip_tasks.dart';

class MemoraServer {
  MemoraServer({
    required OAuthEndpoint oauth,
    required Future<Map<String, String>> Function(String uid) loadGroups,
    required Future<DvcPointData> Function(String groupId) loadDvcData,
    required CalendarLoader loadCalendar,
    required TripTaskLoader loadTripTasks,
    required ShoppingListQueryService shoppingListQuery,
  }) : _oauth = oauth,
       _mcp = McpEndpoint(
         resource: oauth.issuer.resolve('/mcp'),
         verifyToken: oauth.verifyToken,
         tool: DvcAvailablePoints(loadGroups, loadDvcData),
         calendar: CalendarEvents(loadGroups, loadCalendar),
         tripTasks: TripTasks(loadGroups, loadTripTasks),
         shoppingList: ShoppingList(loadGroups, shoppingListQuery),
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
