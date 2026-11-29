import 'package:memora/composition_root/providers/app_availability_providers.dart';
import 'package:memora/application/usecases/app_availability/check_app_availability_usecase.dart';
import 'package:memora/infrastructure/mappers/calendar/firestore_calendar_event_override_mapper.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_event_query_service.dart';
import 'package:memora/application/mappers/calendar/calendar_event_mapper.dart';
import 'package:memora/domain/entities/calendar/calendar_event_override.dart';
import 'package:memora/infrastructure/mappers/calendar/firestore_calendar_event_mapper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:memora/composition_root/factories/auth_service_factory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/domain/entities/calendar/calendar_event.dart';
import 'package:memora/domain/entities/calendar/calendar_label.dart';
import 'package:memora/domain/exceptions/validation_exception.dart';
import 'package:memora/domain/repositories/calendar/calendar_event_repository.dart';
import 'package:memora/domain/repositories/calendar/calendar_label_repository.dart';
import 'package:memora/composition_root/factories/repository_factory.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/infrastructure/mappers/calendar/firestore_calendar_label_mapper.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<Transaction>(),
  MockSpec<WriteBatch>(),
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<QuerySnapshot<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(),
  MockSpec<DocumentSnapshot<Map<String, dynamic>>>(),
])
import 'firestore_calendar_repository_test.mocks.dart';

void main() {
  late MockFirebaseFirestore firestore;
  late MockTransaction transaction;
  late MockDocumentReference labelRef;
  late MockDocumentReference eventRef;
  late MockDocumentReference otherRef;
  late ProviderContainer container;
  late CalendarEventRepository events;
  late CalendarLabelRepository labels;
  late MockDocumentSnapshot eventDoc;
  late MockDocumentSnapshot labelDoc;
  late MockCollectionReference overrideCollection;
  final overrideRefs = <String, MockDocumentReference>{};

  test('Firestoreで予定と個別回の詳細を保存・取得して空文字で解除できる', () {
    final event = CalendarEvent(
      id: 'event',
      groupId: 'group',
      labelType: 'group',
      title: '予定',
      startDateTime: DateTime.utc(2026, 10, 1),
      endDateTime: DateTime.utc(2026, 10, 1),
      isAllDay: true,
      url: 'https://example.com',
      memo: '一行目\n二行目',
      locationName: '駅',
    );
    final doc = MockDocumentSnapshot();
    when(doc.id).thenReturn('event');
    when(doc.data())
        .thenReturn(FirestoreCalendarEventMapper.toFirestore(event));
    final loaded = FirestoreCalendarEventMapper.fromFirestore(doc);
    expect(CalendarEventMapper.toEntity(loaded), event);
    final individual = CalendarEventOverride(
      originalStartDateTime: event.startDateTime,
      isCancelled: true,
    );
    expect(
      FirestoreCalendarEventOverrideMapper.fromFirestore(
        FirestoreCalendarEventOverrideMapper.toFirestore(
          individual,
          eventId: 'event',
          groupId: 'group',
          parentAllDay: true,
        ),
        parentAllDay: true,
      ),
      individual,
    );
    expect(loaded.copyWith(url: '', memo: '', locationName: '').url, '');
  });
  test('Firestoreの任意ラベルの文字色と並び順を往復する', () {
    final doc = MockDocumentSnapshot();
    when(doc.id).thenReturn('label');
    for (final color in ['#FFFFFF', '#123ABC']) {
      final data = {
        'groupId': 'group',
        'name': '全員',
        'color': color,
        'textColor': '#Ab12Cd',
        'sortOrder': 3,
      };
      when(doc.data()).thenReturn(data);
      expect(
        FirestoreCalendarLabelMapper.fromFirestore(doc).textColor,
        '#Ab12Cd',
      );
      when(doc.data())
          .thenReturn({...data, 'textColor': '#Ab12Cd', 'sortOrder': 3});
      expect(
        FirestoreCalendarLabelMapper.fromFirestore(doc).textColor,
        '#Ab12Cd',
      );
      final value = CalendarLabel(
        version: 1,
        id: 'label',
        groupId: 'group',
        name: '全員',
        color: color,
        textColor: '#Ab12Cd',
        sortOrder: 3,
      );
      expect(
        FirestoreCalendarLabelMapper.toCreateFirestore(value)['sortOrder'],
        3,
      );
      expect(
        FirestoreCalendarLabelMapper.toCreateFirestore(value)['textColor'],
        '#Ab12Cd',
      );
      expect(
        FirestoreCalendarLabelMapper.toUpdateFirestore(value)['textColor'],
        '#Ab12Cd',
      );
    }
  });
  setUp(() {
    overrideRefs.clear();
    firestore = MockFirebaseFirestore();
    overrideCollection = MockCollectionReference();
    when(firestore.collection('calendar_event_overrides'))
        .thenReturn(overrideCollection);
    when(overrideCollection.doc(any)).thenAnswer((call) {
      final id = call.positionalArguments.single as String;
      return overrideRefs.putIfAbsent(id, () {
        final ref = MockDocumentReference();
        when(ref.id).thenReturn(id);
        return ref;
      });
    });
    transaction = MockTransaction();
    final labelCollection = MockCollectionReference();
    final eventCollection = MockCollectionReference();
    labelRef = MockDocumentReference();
    eventRef = MockDocumentReference();
    otherRef = MockDocumentReference();
    when(firestore.collection('calendar_labels')).thenReturn(labelCollection);
    when(firestore.collection('calendar_events')).thenReturn(eventCollection);
    when(labelCollection.doc('label')).thenReturn(labelRef);
    when(labelCollection.doc('other')).thenReturn(otherRef);
    when(eventCollection.doc(any)).thenReturn(eventRef);
    when(eventRef.id).thenReturn('event');
    eventDoc = MockDocumentSnapshot();
    labelDoc = MockDocumentSnapshot();
    when(eventDoc.exists).thenReturn(true);
    when(eventDoc.data()).thenReturn({
      'groupId': 'group',
      'labelType': 'custom',
      'labelId': 'label',
      'referencedLabelIds': ['label'],
      'version': 1,
    });
    when(labelDoc.exists).thenReturn(true);
    when(labelDoc.data())
        .thenReturn({'groupId': 'group', 'eventCount': 1, 'version': 1});
    when(transaction.get(eventRef)).thenAnswer((_) async => eventDoc);
    when(transaction.get(labelRef)).thenAnswer((_) async => labelDoc);
    when(transaction.get(otherRef)).thenAnswer((_) async => labelDoc);
    when(firestore.runTransaction<void>(any)).thenAnswer(
      (call) async =>
          await (call.positionalArguments[0]
              as Future<void> Function(Transaction))(transaction),
    );
    when(
      firestore.runTransaction<String>(
        argThat(isA<Future<String> Function(Transaction)>()),
      ),
    ).thenAnswer(
      (call) async =>
          await (call.positionalArguments[0]
              as Future<String> Function(Transaction))(transaction),
    );
    container = ProviderContainer(
      overrides: [
        checkAppAvailabilityUsecaseProvider.overrideWithValue(
          const CheckAppAvailabilityUsecase.unrestricted(),
        ),
        firebaseFirestoreProvider.overrideWithValue(firestore),
        firebaseAuthProvider.overrideWithValue(MockFirebaseAuth()),
      ],
    );
    events = container.read(
      Provider(
        (ref) => RepositoryFactory.create<CalendarEventRepository>(ref: ref),
      ),
    );
    labels = container.read(
      Provider(
        (ref) => RepositoryFactory.create<CalendarLabelRepository>(ref: ref),
      ),
    );
  });
  tearDown(() => container.dispose());

  CalendarEvent event({String id = '', int? version = 1}) => CalendarEvent(
    version: version,
    id: id,
    groupId: 'group',
    labelId: 'label',
    title: '旅行',
    startDateTime: DateTime.utc(2026, 10, 1, 12, 34, 56, 123, 456),
    endDateTime: DateTime.utc(2026, 10, 3),
    isAllDay: false,
  );

  test('移動は元ラベルの件数と系列・取消のグループを同一トランザクションで更新する', () async {
    final source = event(id: 'event').copyWith(
      recurrenceRule: 'FREQ=DAILY;COUNT=10',
      timeZone: 'Asia/Tokyo',
      overrides: [
        CalendarEventOverride(
          originalStartDateTime: DateTime.utc(
            2026,
            10,
            2,
            12,
            34,
            56,
            123,
            456,
          ),
        ),
      ],
    );
    final overrideId = FirestoreCalendarEventOverrideMapper.documentId(
      'event',
      source.overrides.single,
      false,
    );
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data()).thenReturn({
      ...FirestoreCalendarEventMapper.toFirestore(source),
      'version': 1,
      'overrideIds': [overrideId],
    });
    final overrideDoc = MockDocumentSnapshot();
    when(overrideDoc.exists).thenReturn(true);
    when(overrideDoc.data()).thenReturn(
      FirestoreCalendarEventOverrideMapper.toFirestore(
        source.overrides.single,
        eventId: 'event',
        groupId: 'group',
        parentAllDay: false,
        parentDuration: source.duration,
      ),
    );
    final overrideRef = overrideRefs.putIfAbsent(
      overrideId,
      () => MockDocumentReference(),
    );
    when(transaction.get(overrideRef)).thenAnswer((_) async => overrideDoc);
    await events.moveCalendarEvent(
      source,
      source.copyWith(groupId: 'destination', labelType: 'group', labelId: ''),
    );
    final data =
        verify(transaction.update(eventRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['groupId'], 'destination');
    expect(data['version'], 2);
    expect(data['overrideIds'], [overrideId]);
    expect(data['referencedLabelIds'], isEmpty);
    expect(
      (verify(transaction.update(overrideRef, captureAny)).captured.single
          as Map)['groupId'],
      'destination',
    );
    expect(
      (verify(transaction.update(labelRef, captureAny)).captured.single
          as Map)['eventCount'],
      0,
    );
    verifyNever(transaction.delete(eventRef));
    verifyNever(transaction.set(eventRef, any));
  });

  test('固定ラベルの予定は任意ラベルの利用件数を更新せず保存する', () async {
    await events.saveCalendarEvent(
      event().copyWith(labelType: 'member', memberId: 'm', labelId: ''),
    );
    final data =
        verify(transaction.set(eventRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['labelType'], 'member');
    expect(data['memberId'], 'm');
    expect(data['labelId'], isNull);
    expect(data['referencedLabelIds'], isEmpty);
    verifyNever(transaction.get(labelRef));
    verifyNever(transaction.update(labelRef, any));
  });

  test('トランザクションの再実行でも保存する期待値を最新版へ差し替えない', () async {
    final edited = event(id: 'event').copyWith(version: 7);
    when(firestore.runTransaction<void>(any)).thenAnswer((call) async {
      final callback =
          call.positionalArguments.single as Future<void> Function(Transaction);
      for (final version in [7, 8]) {
        when(eventDoc.data()).thenReturn({
          'groupId': 'group',
          'labelId': 'label',
          'labelType': 'custom',
          'referencedLabelIds': ['label'],
          'version': version,
        });
        await callback(transaction);
      }
    });
    await expectLater(
      events.updateCalendarEvent(edited),
      throwsA(
        isA<FirebaseException>().having((e) => e.code, 'code', 'aborted'),
      ),
    );
    final writes = verify(transaction.update(eventRef, captureAny)).captured
        .cast<Map<String, dynamic>>();
    expect(writes.map((data) => data['version']), [8]);
  });

  for (final replace in [false, true]) {
    for (final changeChildren in [false, true]) {
      test(
        '${replace ? '系列変更' : '予定更新'}では${changeChildren ? '追加・変更・削除された個別回だけを保存する' : '未変更の個別回を書き込まない'}',
        () async {
          CalendarEventOverride cancelled(int day) => CalendarEventOverride(
            originalStartDateTime: DateTime.utc(2026, 10, day),
            isCancelled: true,
          );
          final unchanged = cancelled(2);
          final changed = cancelled(3);
          final removed = cancelled(4);
          final expected = event(id: 'event').copyWith(
            recurrenceRule: 'FREQ=DAILY;COUNT=10',
            timeZone: 'Asia/Tokyo',
            overrides: [unchanged, changed, removed],
          );
          String id(CalendarEventOverride value) =>
              FirestoreCalendarEventOverrideMapper.documentId(
                'event',
                value,
                false,
              );
          when(eventDoc.id).thenReturn('event');
          when(eventDoc.data()).thenReturn({
            ...FirestoreCalendarEventMapper.toCreateFirestore(expected),
            'overrideIds': expected.overrides.map(id).toList(),
          });
          for (final value in expected.overrides) {
            final ref = overrideCollection.doc(id(value));
            final doc = MockDocumentSnapshot();
            when(doc.exists).thenReturn(true);
            when(doc.data()).thenReturn({
              ...FirestoreCalendarEventOverrideMapper.toFirestore(
                value,
                eventId: 'event',
                groupId: 'group',
                parentAllDay: false,
              ),
              'createdAt': Timestamp.fromDate(DateTime.utc(2026, 9, 1)),
              'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 9, 2)),
            });
            when(transaction.get(ref)).thenAnswer((_) async => doc);
          }
          final modified = CalendarEventOverride(
            originalStartDateTime: changed.originalStartDateTime,
            isCancelled: true,
          );
          final added = cancelled(5);
          final replacement = expected.copyWith(
            title: '親予定の変更',
            overrides: changeChildren
                ? [unchanged, modified, added]
                : expected.overrides,
          );
          if (replace) {
            await events.replaceCalendarEvent(expected, replacement, null);
          } else {
            await events.updateCalendarEvent(replacement);
          }
          verify(
            transaction.update(
              eventRef,
              argThat(containsPair('title', '親予定の変更')),
            ),
          ).called(1);
          verifyNever(transaction.update(overrideRefs[id(unchanged)]!, any));
          verifyNever(transaction.set(overrideRefs[id(unchanged)]!, any));
          verifyNever(transaction.delete(overrideRefs[id(unchanged)]!));
          if (changeChildren) {
            verifyNever(transaction.update(overrideRefs[id(changed)]!, any));
            verify(
              transaction.set(
                overrideRefs[id(added)]!,
                argThat(containsPair('isCancelled', true)),
              ),
            ).called(1);
            verify(transaction.delete(overrideRefs[id(removed)]!)).called(1);
          } else {
            verifyNever(transaction.set(any, any));
            verifyNever(transaction.delete(any));
            verifyNever(transaction.update(any, any));
          }
        },
      );
    }
  }

  test('単発変更と維持する個別予定の保存は参照数とともに一括更新する', () async {
    final expected = event(id: 'event');
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data())
        .thenReturn(FirestoreCalendarEventMapper.toCreateFirestore(expected));
    final extraRef = MockDocumentReference();
    when(extraRef.id).thenReturn('individual');
    final collection = firestore.collection('calendar_events');
    when(collection.doc()).thenReturn(extraRef);
    await events.replaceCalendarEvent(
      expected,
      expected.copyWith(title: '変更'),
      null,
      preservedEvents: [event().copyWith(title: '個別予定')],
    );
    verifyInOrder([
      transaction.get(eventRef),
      transaction.get(labelRef),
      transaction.update(
        labelRef,
        argThat(
          allOf(
            containsPair('eventCount', 2),
            containsPair('updatedAt', FieldValue.serverTimestamp()),
          ),
        ),
      ),
      transaction.update(eventRef, argThat(containsPair('title', '変更'))),
      transaction.set(extraRef, argThat(containsPair('title', '個別予定'))),
    ]);
  });
  test('系列分割は全読取の後に両系列と参照数を一括保存する', () async {
    final original = event(id: 'event')
        .copyWith(recurrenceRule: 'FREQ=DAILY;COUNT=5', timeZone: 'Asia/Tokyo');
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data())
        .thenReturn(FirestoreCalendarEventMapper.toCreateFirestore(original));
    final expected = CalendarEventMapper.toEntity(
      FirestoreCalendarEventMapper.fromFirestore(eventDoc),
    );
    final nextRef = MockDocumentReference();
    when(nextRef.id).thenReturn('following');
    final collection = firestore.collection('calendar_events');
    when(collection.doc()).thenReturn(nextRef);
    final head = expected.copyWith(recurrenceRule: 'FREQ=DAILY;COUNT=2');
    final tail = expected.copyWith(
      id: '',
      recurrenceRule: 'FREQ=DAILY;COUNT=3',
      startDateTime: expected.startDateTime.add(const Duration(days: 2)),
      endDateTime: expected.endDateTime.add(const Duration(days: 2)),
    );
    await events.replaceCalendarEvent(expected, head, tail);
    verifyInOrder([
      transaction.get(eventRef),
      transaction.get(labelRef),
      transaction.update(
        labelRef,
        argThat(
          allOf(
            containsPair('eventCount', 2),
            containsPair('updatedAt', FieldValue.serverTimestamp()),
          ),
        ),
      ),
      transaction.update(
        eventRef,
        argThat(containsPair('recurrenceRule', 'FREQ=DAILY;COUNT=2')),
      ),
      transaction.set(
        nextRef,
        argThat(containsPair('recurrenceRule', 'FREQ=DAILY;COUNT=3')),
      ),
    ]);
    await expectLater(
      events.replaceCalendarEvent(expected.copyWith(title: '古い内容'), head, tail),
      throwsA(isA<ValidationException>()),
    );
    verifyNever(transaction.set(any, any));
  });

  test('Firestoreでは系列と個別回と各ラベルの参照を同時に保存する', () async {
    final value = event().copyWith(
      recurrenceRule: 'FREQ=DAILY;COUNT=3',
      timeZone: 'Asia/Tokyo',
      overrides: [
        CalendarEventOverride(
          originalStartDateTime: event().startDateTime.add(
            const Duration(days: 1),
          ),
          isCancelled: true,
        ),
      ],
    );
    await events.saveCalendarEvent(value);
    final data =
        verify(transaction.set(eventRef, captureAny)).captured.single
            as Map<String, dynamic>;
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data()).thenReturn(data);
    final saved = FirestoreCalendarEventMapper.fromFirestore(eventDoc);
    expect(saved.recurrenceRule, value.recurrenceRule);
    expect(saved.timeZone, 'Asia/Tokyo');
    expect(data.containsKey('overrides'), isFalse);
    expect(data.containsKey('cancelledOccurrences'), isFalse);
    final overrideData =
        verify(transaction.set(overrideRefs.values.single, captureAny))
                .captured
                .single
            as Map<String, dynamic>;
    expect(overrideData['eventId'], 'event');
    expect(overrideData['groupId'], 'group');
    expect(overrideData.containsKey('labelId'), isFalse);
    expect(overrideData['isCancelled'], true);
    expect(overrideData.containsKey('startDateTime'), isFalse);
    expect(data['overrideIds'], [overrideRefs.keys.single]);
    verifyNever(transaction.update(otherRef, any));
  });

  CalendarEvent recurring() => event(id: 'event').copyWith(
    recurrenceRule: 'FREQ=DAILY;COUNT=3',
    timeZone: 'Asia/Tokyo',
    overrides: [
      CalendarEventOverride(
        originalStartDateTime: event().startDateTime.add(
          const Duration(days: 1),
        ),
        isCancelled: true,
      ),
    ],
  );

  Map<String, dynamic> cancellation(CalendarEvent value) => {
    'eventId': value.id,
    'groupId': value.groupId,
    'originalStartDateTime': Timestamp.fromDate(
      value.overrides.single.originalStartDateTime,
    ),
    'isCancelled': true,
    'title': null,
    'labelId': null,
    'startDateTime': null,
    'endDateTime': null,
    'isAllDay': null,
  };

  void stored(CalendarEvent value) {
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data()).thenReturn({
      ...FirestoreCalendarEventMapper.toCreateFirestore(
        value.copyWith(overrides: []),
      ),
      'overrideIds': ['stored'],
    });
    final ref = overrideCollection.doc('stored');
    final doc = MockDocumentSnapshot();
    when(doc.exists).thenReturn(true);
    when(doc.data()).thenReturn(cancellation(value));
    when(transaction.get(ref)).thenAnswer((_) async => doc);
    when(ref.get()).thenAnswer((_) async => doc);
  }

  Future<List<CalendarEventDto>> readStoredEvents() async {
    final query = MockQuery();
    final snapshot = MockQuerySnapshot();
    final doc = MockQueryDocumentSnapshot();
    when(doc.id).thenReturn('event');
    when(doc.data()).thenReturn(eventDoc.data()!);
    final collection = firestore.collection('calendar_events');
    when(collection.where('groupId', isEqualTo: 'group')).thenReturn(query);
    when(query.get()).thenAnswer((_) async => snapshot);
    when(snapshot.docs).thenReturn([doc]);
    final cancellationsQuery = MockQuery();
    final cancellationsSnapshot = MockQuerySnapshot();
    final cancellationDoc = MockQueryDocumentSnapshot();
    when(cancellationDoc.data()).thenReturn(cancellation(recurring()));
    when(cancellationsSnapshot.docs).thenReturn([cancellationDoc]);
    when(overrideCollection.where('eventId', isEqualTo: 'event'))
        .thenReturn(cancellationsQuery);
    when(cancellationsQuery.where('groupId', isEqualTo: 'group'))
        .thenReturn(cancellationsQuery);
    when(cancellationsQuery.get())
        .thenAnswer((_) async => cancellationsSnapshot);
    final result = await FirestoreCalendarEventQueryService(
      firestore: firestore,
    ).getCalendarEventsByGroupId('group');
    return result;
  }

  test('通常の取得で取消しを復元し読取トランザクションを実行しない', () async {
    final value = recurring();
    stored(value);
    final result = await readStoredEvents();
    expect(result.single.overrides, value.overrides);
    verifyNever(firestore.runTransaction(any));
    verifyNever(overrideRefs['stored']!.get());
    verifyNever(transaction.get(any));
  });

  test('系列変更で取消しを維持し個別変更の競合も照合する', () async {
    final value = recurring();
    stored(value);
    await events.replaceCalendarEvent(
      value,
      value.copyWith(title: '系列変更'),
      null,
    );
    final data =
        verify(transaction.set(any, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['eventId'], 'event');
    expect(data['isCancelled'], true);
    clearInteractions(transaction);
    await expectLater(
      events.replaceCalendarEvent(value.copyWith(overrides: []), value, null),
      throwsA(isA<ValidationException>()),
    );
    verifyNever(transaction.update(any, any));
    verifyNever(transaction.set(any, any));
    verifyNever(transaction.delete(any));
  });

  test('個別変更のリセットと系列削除は独立した個別回も削除する', () async {
    final value = recurring();
    stored(value);
    await events.updateCalendarEvent(value.copyWith(overrides: []));
    verify(transaction.delete(overrideRefs['stored']!)).called(1);
    final data =
        verify(transaction.update(eventRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['overrideIds'], isEmpty);
    expect(data['version'], 2);
    await events.deleteCalendarEvent('event', expectedVersion: 1);
    verify(transaction.delete(overrideRefs['stored']!)).called(1);
    verify(transaction.delete(eventRef)).called(1);
  });

  test('系列分割で個別回を後半に移し前半の対象から削除する', () async {
    final value = recurring();
    stored(value);
    final nextRef = MockDocumentReference();
    when(nextRef.id).thenReturn('following');
    final collection = firestore.collection('calendar_events');
    when(collection.doc()).thenReturn(nextRef);
    await events.replaceCalendarEvent(
      value,
      value.copyWith(recurrenceRule: 'FREQ=DAILY;COUNT=1', overrides: []),
      value.copyWith(
        id: '',
        startDateTime: value.startDateTime.add(const Duration(days: 1)),
        endDateTime: value.endDateTime.add(const Duration(days: 1)),
        recurrenceRule: 'FREQ=DAILY;COUNT=2',
      ),
    );
    verify(transaction.delete(overrideRefs['stored']!)).called(1);
    final writes = verify(transaction.set(any, captureAny)).captured
        .cast<Map<String, dynamic>>();
    expect(
      writes
          .where((row) => row['eventId'] == 'following')
          .single['isCancelled'],
      true,
    );
  });

  test('取消を持つ系列のラベル変更でも参照数は系列1件として更新する', () async {
    final collection = firestore.collection('calendar_labels');
    for (final id in ['old', 'new1', 'new2']) {
      final ref = MockDocumentReference();
      when(collection.doc(id)).thenReturn(ref);
      when(transaction.get(ref)).thenAnswer((_) async => labelDoc);
    }
    when(eventDoc.data()).thenReturn({
      'groupId': 'group',
      'labelId': 'label',
      'referencedLabelIds': ['label'],
      'version': 1,
    });
    final value = event(id: 'event').copyWith(
      labelId: 'other',
      recurrenceRule: 'FREQ=DAILY;COUNT=3',
      timeZone: 'Asia/Tokyo',
      overrides: [
        for (var day = 1; day <= 2; day++)
          CalendarEventOverride(
            originalStartDateTime: event().startDateTime.add(
              Duration(days: day),
            ),
            isCancelled: true,
          ),
      ],
    );
    await events.updateCalendarEvent(value);
    verify(
      transaction.update(eventRef, argThat(containsPair('labelId', 'other'))),
    ).called(1);
    verify(transaction.update(labelRef, argThat(containsPair('eventCount', 0))))
        .called(1);
    verify(
      transaction.update(
        otherRef,
        argThat(
          allOf(
            containsPair('eventCount', 2),
            containsPair('updatedAt', FieldValue.serverTimestamp()),
          ),
        ),
      ),
    ).called(1);
  });

  test('予定の新規保存は同じグループのラベルを検証し参照数と予定を同時に保存する', () async {
    final id = await events.saveCalendarEvent(event());
    expect(id, 'event');
    verify(
      transaction.update(
        labelRef,
        argThat(
          allOf(
            containsPair('eventCount', 2),
            containsPair('updatedAt', FieldValue.serverTimestamp()),
          ),
        ),
      ),
    ).called(1);
    final data =
        verify(transaction.set(eventRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['title'], '旅行');
    expect(data['version'], 1);
    expect(
      (data['startDateTime'] as Timestamp).toDate().microsecondsSinceEpoch,
      event().startDateTime.microsecondsSinceEpoch,
    );
  });

  test('並び替えは全ラベルのグループを確認して取得時の期待値と順序を一括更新する', () async {
    when(labelDoc.data())
        .thenReturn({'groupId': 'group', 'eventCount': 1, 'version': 4});
    final otherDoc = MockDocumentSnapshot();
    when(otherDoc.exists).thenReturn(true);
    when(otherDoc.data())
        .thenReturn({'groupId': 'group', 'eventCount': 1, 'version': 7});
    when(transaction.get(otherRef)).thenAnswer((_) async => otherDoc);
    await labels.reorderCalendarLabels(
      'group',
      ['other', 'label'],
      expectedVersions: {'other': 7, 'label': 4},
    );
    final first =
        verify(transaction.update(otherRef, captureAny)).captured.single
            as Map<String, dynamic>;
    final last =
        verify(transaction.update(labelRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(first['sortOrder'], 0);
    expect(first['version'], 8);
    expect(last['version'], 5);
    expect(last['sortOrder'], 1);
    expect(first.keys.toSet(), {'sortOrder', 'version', 'updatedAt'});
    expect(last.keys.toSet(), {'sortOrder', 'version', 'updatedAt'});
  });
  test('並び替えに別グループが混ざると更新を一件も書き込まない', () async {
    final foreign = MockDocumentSnapshot();
    when(foreign.exists).thenReturn(true);
    when(foreign.data()).thenReturn({'groupId': 'foreign'});
    when(transaction.get(otherRef)).thenAnswer((_) async => foreign);
    await expectLater(
      labels.reorderCalendarLabels(
        'group',
        ['label', 'other'],
        expectedVersions: {'label': 1, 'other': 1},
      ),
      throwsA(isA<ValidationException>()),
    );
    verifyNever(transaction.update(any, any));
  });
  test('別グループのラベルを拒否しトランザクションに書き込みを残さない', () async {
    when(labelDoc.data())
        .thenReturn({'groupId': 'other-group', 'eventCount': 1});
    await expectLater(
      events.saveCalendarEvent(event()),
      throwsA(isA<ValidationException>()),
    );
    verifyNever(transaction.set(any, any));
    verifyNever(transaction.update(any, any));
  });

  test('ラベルの付け替えと削除で旧ラベルと新ラベルの参照数を同時に更新する', () async {
    await events.updateCalendarEvent(
      event(id: 'event').copyWith(labelId: 'other'),
    );
    verify(transaction.update(labelRef, argThat(containsPair('eventCount', 0))))
        .called(1);
    verify(
      transaction.update(
        otherRef,
        argThat(
          allOf(
            containsPair('eventCount', 2),
            containsPair('updatedAt', FieldValue.serverTimestamp()),
          ),
        ),
      ),
    ).called(1);
    await events.deleteCalendarEvent('event', expectedVersion: 1);
    verify(transaction.delete(eventRef)).called(1);
    verify(transaction.update(labelRef, argThat(containsPair('eventCount', 0))))
        .called(1);
  });

  test('使用中ラベルの削除とグループ変更を拒否し名前と色だけの変更を許可する', () async {
    await expectLater(
      labels.deleteCalendarLabel('label', expectedVersion: 1),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      labels.saveCalendarLabel(
        CalendarLabel(
          id: 'label',
          groupId: 'other',
          name: '全員',
          color: '#FFFFFF',
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    await labels.saveCalendarLabel(
      CalendarLabel(
        version: 1,
        id: 'label',
        groupId: 'group',
        name: '全員',
        color: '#FFFFFF',
      ),
    );
    final data =
        verify(transaction.update(labelRef, captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['name'], '全員');
    expect(data['color'], '#FFFFFF');
    expect(data.containsKey('eventCount'), isFalse);
    expect(data['version'], 2);
  });

  final conflict = throwsA(
    isA<FirebaseException>().having((e) => e.code, 'code', 'aborted'),
  );
  for (final version in <int?>[null, 0, 2]) {
    for (final operation in [
      '更新',
      '個別回',
      '系列分割',
      '削除',
      'ラベル編集',
      '並べ替え',
      'ラベル削除',
    ]) {
      test('$operation は期待バージョン$version の競合で一切書き込まない', () async {
        final value = event(id: 'event', version: version);
        final action = switch (operation) {
          '更新' => events.updateCalendarEvent(value),
          '個別回' => events.updateCalendarEvent(
            value.copyWith(
              recurrenceRule: 'FREQ=DAILY;COUNT=3',
              timeZone: 'Asia/Tokyo',
              overrides: recurring().overrides,
            ),
          ),
          '系列分割' => events.replaceCalendarEvent(value, value, event()),
          '削除' => events.deleteCalendarEvent('event', expectedVersion: version),
          'ラベル編集' => labels.saveCalendarLabel(
            CalendarLabel(
              id: 'label',
              groupId: 'group',
              name: '変更',
              color: '#FFFFFF',
              version: version,
            ),
          ),
          '並べ替え' => labels.reorderCalendarLabels(
            'group',
            ['label', 'other'],
            expectedVersions: {'label': 1, 'other': ?version},
          ),
          _ => labels.deleteCalendarLabel('label', expectedVersion: version),
        };
        await expectLater(action, conflict);
        verifyNever(transaction.update(any, any));
        verifyNever(transaction.set(any, any));
        verifyNever(transaction.delete(any));
      });
    }
  }
  test('系列置換はreplacementの値ではなく取得時の期待バージョンを使う', () async {
    final expected = event(id: 'event');
    when(eventDoc.id).thenReturn('event');
    when(eventDoc.data())
        .thenReturn(FirestoreCalendarEventMapper.toCreateFirestore(expected));
    await events.replaceCalendarEvent(
      expected,
      expected.copyWith(version: 99),
      null,
    );
    verify(transaction.update(eventRef, argThat(containsPair('version', 2))))
        .called(1);
  });
  test('削除済みの予定とラベルは競合として通知する', () async {
    when(eventDoc.data()).thenReturn(null);
    when(eventDoc.exists).thenReturn(false);
    when(labelDoc.data()).thenReturn(null);
    when(labelDoc.exists).thenReturn(false);
    await expectLater(
      events.deleteCalendarEvent('event', expectedVersion: 1),
      conflict,
    );
    await expectLater(
      labels.deleteCalendarLabel('label', expectedVersion: 1),
      conflict,
    );
    verifyNever(transaction.delete(any));
  });

  test('ラベルの作成はバージョン1と参照数0で保存する', () async {
    final collection =
        firestore.collection('calendar_labels') as MockCollectionReference;
    when(collection.add(any)).thenAnswer((_) async => labelRef);
    when(labelRef.id).thenReturn('label');
    final id = await labels.saveCalendarLabel(
      CalendarLabel(id: '', groupId: 'group', name: '新規', color: '#FFFFFF'),
    );
    expect(id, 'label');
    final data =
        verify(collection.add(captureAny)).captured.single
            as Map<String, dynamic>;
    expect(data['version'], 1);
    expect(data['eventCount'], 0);
  });

  test('内部の参照数更新はラベルの編集バージョンを変更しない', () async {
    await events.updateCalendarEvent(
      event(id: 'event').copyWith(labelId: 'other'),
    );
    final writes = verify(transaction.update(any, captureAny)).captured
        .whereType<Map>();
    final counts = writes
        .where((data) => data.containsKey('eventCount'))
        .toList();
    expect(counts, hasLength(2));
    for (final data in counts) {
      expect(data, isNot(contains('version')));
      expect(data['updatedAt'], FieldValue.serverTimestamp());
      expect(data, isNot(contains('createdAt')));
    }
  });

  test('未使用ラベルの削除は取得した期待値が一致する場合に成功する', () async {
    when(labelDoc.data())
        .thenReturn({'groupId': 'group', 'eventCount': 0, 'version': 4});
    await labels.deleteCalendarLabel('label', expectedVersion: 4);
    verify(transaction.delete(labelRef)).called(1);
  });
}
