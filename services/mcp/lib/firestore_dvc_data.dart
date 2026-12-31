import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';
import 'package:memora_core/application/queries/shopping_list_query_service.dart';
import 'package:memora_core/infrastructure/shopping_list/shopping_history_paging.dart';

import 'package:memora_core/application/queries/order_by.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_limited_points_usecase.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_point_contracts_usecase.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_point_usages_usecase.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

import 'package:memora_core/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora_core/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora_core/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora_core/application/mappers/calendar/trip_calendar_event_mapper.dart';
import 'package:memora_core/application/models/calendar_display_period.dart';
import 'package:memora_core/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora_core/application/usecases/calendar/get_calendar_events_usecase.dart';
import 'package:memora_core/infrastructure/calendar/calendar_firestore_mapper.dart';
import 'package:memora_core/infrastructure/calendar/calendar_firestore_query.dart';
import 'package:memora_core/infrastructure/services/iana_calendar_time_zone.dart';

import 'package:memora_core/application/dtos/trip/task_dto.dart';
import 'package:memora_core/application/queries/trip/task_query_service.dart';
import 'package:memora_core/application/usecases/trip/get_tasks_by_trip_id_usecase.dart';
import 'package:memora_core/infrastructure/shopping_list/shopping_list_firestore_mapper.dart';
import 'package:memora_core/infrastructure/trip/task_firestore_mapper.dart';

import 'dvc_available_points.dart';

class FirestoreDvcData implements ShoppingListQueryService {
  const FirestoreDvcData({
    required this.client,
    required this.runQuery,
    required this.accessToken,
  });

  final HttpClient client;
  final Uri runQuery;
  final Future<String> Function() accessToken;

  Future<Map<String, String>> loadGroups(String uid) async {
    final token = await accessToken();
    final members = await _documents(
      'members',
      uid,
      token,
      field: 'accountId',
      limit: 1,
    );
    final member = members.firstOrNull;
    if (member == null) return {};
    final memberships = await _documents(
      'group_members',
      member.id,
      token,
      field: 'memberId',
    );
    final ids = <String>{};
    for (final membership in memberships) {
      final id = membership.text('groupId');
      if (id != null &&
          id.isNotEmpty &&
          !id.contains('/') &&
          id != '.' &&
          id != '..' &&
          membership.id == '$id:${member.id}') {
        ids.add(id);
      }
    }
    final groups = await Future.wait(ids.map((id) => _loadGroup(id, token)));
    return Map.fromEntries(groups.nonNulls);
  }

  Future<MapEntry<String, String>?> _loadGroup(String id, String token) async {
    final group = await _getDocument('groups', id, token);
    return group == null ? null : MapEntry(id, group.text('name')!);
  }

  Future<_Document?> _getDocument(
    String collection,
    String id,
    String token,
  ) async {
    final segments = runQuery.pathSegments;
    final uri = runQuery.replace(
      pathSegments: [
        ...segments.take(segments.length - 1),
        'documents',
        collection,
        id,
      ],
    );
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    final response = await request.close();
    if (response.statusCode == HttpStatus.ok) {
      final document = jsonDecode(await utf8.decoder.bind(response).join());
      return _Document(id, document['fields'] as Map<String, dynamic>? ?? {});
    }
    await response.drain<void>();
    if (response.statusCode == HttpStatus.notFound) return null;
    throw HttpException('Firestoreの読み取りに失敗しました (${response.statusCode})。');
  }

  Future<List<TaskDto>?> loadTripTasks(String groupId, String tripId) async {
    final token = await accessToken();
    final trip = await _getDocument('trip_entries', tripId, token);
    if (trip?.text('groupId') != groupId) return null;

    return GetTasksByTripIdUsecase(
      _TripTaskQuery((id, orderBy) async {
        final docs = await _runQuery(
          'tasks',
          {'tripId': id, 'groupId': groupId},
          token,
          orderBy: orderBy,
        );
        return [
          for (final doc in docs)
            TaskFirestoreMapper.fromFields(doc.id, doc.decodeFields()),
        ];
      }),
    ).execute(tripId);
  }

  @override
  Stream<List<ShoppingListItemDto>> watchUnchecked(String groupId) async* {
    final docs = await _runQuery(ShoppingListFirestoreMapper.collection, {
      'groupId': groupId,
      ShoppingListFirestoreMapper.listedField: true,
    }, await accessToken());
    final fields = docs.map((doc) => doc.decodeFields()).toList()
      ..sort(ShoppingListFirestoreMapper.compareUnchecked<DateTime>);
    yield fields.map(ShoppingListFirestoreMapper.fromFields).toList();
  }

  @override
  Future<ShoppingHistoryPage> getHistory(
    String groupId, {
    ShoppingHistoryCursor? after,
  }) async {
    final collection = ShoppingListFirestoreMapper.collection;
    const field = ShoppingListFirestoreMapper.purchasedAtField;
    final docs = await _runQuery(
      collection,
      {'groupId': groupId},
      await accessToken(),
      additionalFilters: const [
        {
          'unaryFilter': {
            'field': {'fieldPath': field},
            'op': 'IS_NOT_NULL',
          },
        },
      ],
      orderBy: const [
        OrderBy(field, descending: true),
        OrderBy('__name__', descending: true),
      ],
      limit: shoppingHistoryPageSize + 1,
      startAfter: after == null
          ? null
          : [
              {'timestampValue': after.purchasedAt.toUtc().toIso8601String()},
              {'referenceValue': _shoppingItemReference(groupId, after.name)},
            ],
    );
    return shoppingHistoryPage([
      for (final doc in docs)
        ShoppingListFirestoreMapper.fromFields(doc.decodeFields()),
    ]);
  }

  String _shoppingItemReference(String groupId, String name) {
    final bytes = utf8.encode(jsonEncode([groupId, name]));
    final id = base64Url.encode(sha256.convert(bytes).bytes);
    final parent = runQuery.pathSegments.skip(1).take(4).join('/');
    return '$parent/documents/${ShoppingListFirestoreMapper.collection}/$id';
  }

  Future<DvcPointData> load(String groupId) async {
    final token = await accessToken();
    try {
      final queries = DvcFirestoreQueries((collection, filters, orderBy) async {
        final docs = await _runQuery(
          collection,
          filters,
          token,
          orderBy: orderBy,
        );
        return [
          for (final doc in docs) (id: doc.id, fields: doc.decodeFields()),
        ];
      });
      final contracts = await GetDvcPointContractsUsecase(queries)
          .execute(groupId);
      final contractIds = contracts.map((contract) => contract.id).toList();
      final usages = await GetDvcPointUsagesUsecase(queries)
          .execute(groupId, contractIds: contractIds);
      final limitedPoints = await GetDvcLimitedPointsUsecase(queries)
          .execute(groupId, contractIds: contractIds);
      return DvcPointData(
        contracts: contracts,
        usages: usages,
        limitedPoints: limitedPoints,
      );
    } on FormatException {
      throw StateError('Firestoreから有効なDVCデータを取得できませんでした。');
    }
  }

  Future<List<CalendarEventDto>> loadCalendar(
    String groupId,
    CalendarEventSource source,
    CalendarDisplayPeriod period,
    String zone,
  ) async {
    final token = await accessToken();
    final timeZone = IanaCalendarTimeZone();
    final display = GetCalendarEventsUsecase(
      CalendarRecurrenceExpander(timeZone),
    );
    Future<List<_Document>> read(CalendarFirestoreQuery query) =>
        _calendarDocuments(query, groupId, token, period);

    Future<List<CalendarEventDto>> readEvents(
      CalendarFirestoreQuery query,
    ) async => [
      for (final doc in await read(query))
        CalendarFirestoreMapper.displayEvent(doc.id, doc.decodeFields()),
    ];

    return switch (source) {
      CalendarEventSource.calendar => display.readForDisplay(
        period,
        loadSingle: () => readEvents(CalendarFirestoreQuery.single),
        loadRecurring: () => readEvents(CalendarFirestoreQuery.recurring),
      ),
      CalendarEventSource.trip => display.selectForDisplay(
        TripCalendarEventMapper.toCalendarEvents([
          for (final doc in await read(CalendarFirestoreQuery.trips))
            _trip(doc, groupId),
        ]),
        period,
      ),
      CalendarEventSource.itinerary => display.selectForDisplay(
        ItineraryCalendarEventMapper.toCalendarEvents([
          for (final doc in await read(CalendarFirestoreQuery.itinerary))
            CalendarFirestoreMapper.itineraryItem(
              doc.id,
              doc.decodeFields(),
              groupId,
            ),
        ]),
        period,
      ),
      CalendarEventSource.external => throw ArgumentError.value(source),
    };
  }

  TripEntryDto _trip(_Document doc, String groupId) {
    final fields = doc.decodeFields();
    return TripEntryDto(
      id: doc.id,
      groupId: groupId,
      year: fields['year'] as int? ?? 0,
      name: fields['name'] as String?,
      startDate: DateTime.parse(fields['startDate'] as String),
      endDate: DateTime.parse(fields['endDate'] as String),
    );
  }

  Future<List<_Document>> _calendarDocuments(
    CalendarFirestoreQuery query,
    String groupId,
    String token,
    CalendarDisplayPeriod period,
  ) {
    final end = query.upperBound(period);
    return _runQuery(
      query.collection,
      {'groupId': groupId},
      token,
      additionalFilters: [
        if (query == CalendarFirestoreQuery.single ||
            query == CalendarFirestoreQuery.recurring)
          {
            'unaryFilter': {
              'field': {'fieldPath': 'recurrenceRule'},
              'op': query == CalendarFirestoreQuery.single
                  ? 'IS_NULL'
                  : 'IS_NOT_NULL',
            },
          },
        if (query == CalendarFirestoreQuery.trips) ...[
          _periodFilter(
            query.endField,
            'GREATER_THAN_OR_EQUAL',
            period.firstDate,
            dateOnly: true,
          ),
          _periodFilter(
            query.startField,
            'LESS_THAN',
            period.afterLastDate,
            dateOnly: true,
          ),
        ] else ...[
          _periodFilter(
            query.endField,
            'GREATER_THAN_OR_EQUAL',
            query.lowerBound(period),
          ),
          if (end != null) _periodFilter(query.startField, 'LESS_THAN', end),
        ],
      ],
      orderBy: [
        OrderBy(query.endField),
        OrderBy(query.startField),
        if (query == CalendarFirestoreQuery.recurring)
          const OrderBy('recurrenceRule'),
      ],
    );
  }

  Map<String, Object> _periodFilter(
    String field,
    String op,
    DateTime value, {
    bool dateOnly = false,
  }) => {
    'fieldFilter': {
      'field': {'fieldPath': field},
      'op': op,
      'value': dateOnly
          ? {'stringValue': value.toIso8601String().split('T').first}
          : {'timestampValue': value.toUtc().toIso8601String()},
    },
  };

  Future<List<_Document>> _documents(
    String collection,
    String value,
    String token, {
    String field = 'groupId',
    int? limit,
  }) => _runQuery(collection, {field: value}, token, limit: limit);

  Future<List<_Document>> _runQuery(
    String collection,
    Map<String, Object> filters,
    String token, {
    List<OrderBy> orderBy = const [],
    List<Map<String, Object>> additionalFilters = const [],
    int? limit,
    List<Map<String, Object>>? startAfter,
  }) async {
    final request = await client.postUrl(runQuery);
    request.followRedirects = false;
    request.headers
      ..contentType = ContentType.json
      ..set(HttpHeaders.authorizationHeader, 'Bearer $token');
    request.write(
      jsonEncode({
        'structuredQuery': {
          'limit': ?limit,
          'from': [
            {'collectionId': collection},
          ],
          'where': _where(filters, additionalFilters),
          if (startAfter != null)
            'startAt': {'values': startAfter, 'before': false},
          if (orderBy.isNotEmpty)
            'orderBy': [
              for (final order in orderBy)
                {
                  'field': {'fieldPath': order.field},
                  'direction': order.descending ? 'DESCENDING' : 'ASCENDING',
                },
            ],
        },
      }),
    );
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('Firestoreの読み取りに失敗しました (${response.statusCode})。');
    }
    final rows = jsonDecode(await utf8.decoder.bind(response).join()) as List;
    return [
      for (final row in rows)
        if (row['document'] case final Map<String, dynamic> document)
          _Document(
            (document['name'] as String).split('/').last,
            document['fields'] as Map<String, dynamic>,
          ),
    ];
  }

  Map<String, Object> _where(
    Map<String, Object> filters,
    List<Map<String, Object>> additionalFilters,
  ) {
    final clauses = <Map<String, Object>>[
      for (final entry in filters.entries)
        {
          'fieldFilter': {
            'field': {'fieldPath': entry.key},
            'op': 'EQUAL',
            'value': switch (entry.value) {
              final bool value => {'booleanValue': value},
              final value => {'stringValue': value},
            },
          },
        },
    ];
    clauses.addAll(additionalFilters);
    return clauses.length == 1
        ? clauses.single
        : {
            'compositeFilter': {'op': 'AND', 'filters': clauses},
          };
  }
}

class _TripTaskQuery implements TaskQueryService {
  const _TripTaskQuery(this.load);

  final Future<List<TaskDto>> Function(String, List<OrderBy>) load;

  @override
  Future<List<TaskDto>> getTasksByTripId(
    String tripId, {
    List<OrderBy>? orderBy,
  }) => load(tripId, orderBy ?? const []);
}

class _Document {
  const _Document(this.id, this.fields);

  final String id;
  final Map<String, dynamic> fields;

  String? text(String field) => fields[field]?['stringValue'] as String?;

  Map<String, Object?> decodeFields() => {
    for (final entry in fields.entries) entry.key: _decodeValue(entry.value),
  };

  Object? _decodeValue(Map<String, dynamic> value) {
    if (value['integerValue'] case final String integer)
      return int.parse(integer);
    if (value['timestampValue'] case final String timestamp) {
      return DateTime.parse(timestamp).toUtc();
    }
    if (value['arrayValue'] case final Map<String, dynamic> array) {
      return [
        for (final item in array['values'] as List? ?? const [])
          _decodeValue(item as Map<String, dynamic>),
      ];
    }
    return value['stringValue'] ??
        value['doubleValue'] ??
        value['booleanValue'];
  }
}
