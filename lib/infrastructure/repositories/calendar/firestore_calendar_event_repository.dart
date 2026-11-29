import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';
import 'package:memora/infrastructure/services/firestore_version_check.dart';
import 'package:memora/infrastructure/services/calendar_event_content.dart';
import 'package:memora/application/mappers/calendar/calendar_event_mapper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/domain/entities/calendar/calendar_event.dart';
import 'package:memora/domain/exceptions/validation_exception.dart';
import 'package:memora/domain/repositories/calendar/calendar_event_repository.dart';
import 'package:memora/infrastructure/services/firestore_calendar_event_store.dart';
import 'package:memora/infrastructure/services/validate_calendar_recurrence.dart';

class FirestoreCalendarEventRepository implements CalendarEventRepository {
  FirestoreCalendarEventRepository({
    required this._firestore,
    this.sharedCache,
    this.currentOwnerId,
  });
  final FirebaseFirestore _firestore;
  final SharedCalendarCache? sharedCache;
  final String? Function()? currentOwnerId;

  Future<void> _applyCacheChanges(
    String? owner,
    List<CalendarEventCacheChange> changes,
  ) async {
    if (owner != null) {
      await sharedCache?.applyEventChanges(
        owner,
        changes,
        committedAt: DateTime.now().microsecondsSinceEpoch,
      );
    }
  }

  CalendarEventCacheChange _saved(
    CalendarEvent event,
    String id,
    Map<String, dynamic> data,
  ) => (
    groupId: event.groupId,
    eventId: id,
    event: _store.displayEvent(id, data),
    recurrenceEnd: (data['recurrenceEndDateTime'] as Timestamp).toDate(),
    version: data['version'] as int?,
  );

  CalendarEventCacheChange _removed(String groupId, String id, int? version) =>
      (
        groupId: groupId,
        eventId: id,
        event: null,
        recurrenceEnd: null,
        version: version,
      );

  late final _store = FirestoreCalendarEventStore(_firestore);
  DocumentReference<Map<String, dynamic>> _label(String id) =>
      _firestore.collection('calendar_labels').doc(id);
  Set<String> _references(Map<String, dynamic> data) =>
      (data['referencedLabelIds'] as List).cast<String>().toSet();

  Future<void> _adjustLabels(
    Transaction transaction,
    String groupId,
    Set<String> before,
    Set<String> after,
  ) async {
    final snapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
    for (final id in {...before, ...after}) {
      final label = await transaction.get(_label(id));
      if (!label.exists || label.data()!['groupId'] != groupId) {
        throw ValidationException('同じグループの色ラベルを指定してください');
      }
      snapshots[id] = label;
    }
    for (final id in snapshots.keys) {
      final delta =
          (after.contains(id) ? 1 : 0) - (before.contains(id) ? 1 : 0);
      if (delta != 0) {
        transaction.update(_label(id), {
          'eventCount': (snapshots[id]!.data()!['eventCount'] as int) + delta,
          ...FirestoreWriteMetadata.forUpdate(),
        });
      }
    }
  }

  @override
  Future<void> moveCalendarEvent(
    CalendarEvent expected,
    CalendarEvent replacement,
  ) async {
    if (replacement.id != expected.id ||
        replacement.groupId == expected.groupId) {
      throw ValidationException('移動する予定の指定が不正です');
    }
    validateCalendarRecurrence(replacement);
    final ref = _firestore.collection('calendar_events').doc(expected.id);
    final owner = currentOwnerId?.call();
    List<CalendarEventCacheChange> changes = const [];
    await _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      FirestoreVersionCheck.requireMatch(snapshot.data(), expected.version);
      final current = CalendarEventMapper.toEntity(
        await _store.read(snapshot, transaction: transaction),
      );
      if (calendarEventContent(current.copyWith(overrides: const [])) !=
          calendarEventContent(expected.copyWith(overrides: const []))) {
        throw ValidationException('予定が変更されています。再読み込みしてからやり直してください');
      }
      final moved = replacement.copyWith(
        version: expected.version,
        overrides: current.overrides,
      );
      final data = _store.data(moved, expected.id, create: false);
      final before = _references(snapshot.data()!);
      final after = _references(data);
      final labels = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final id in {...before, ...after}) {
        final label = await transaction.get(_label(id));
        final groupId = after.contains(id) ? moved.groupId : expected.groupId;
        if (!label.exists || label.data()!['groupId'] != groupId) {
          throw ValidationException('同じグループの色ラベルを指定してください');
        }
        labels[id] = label;
      }
      for (final entry in labels.entries) {
        final delta =
            (after.contains(entry.key) ? 1 : 0) -
            (before.contains(entry.key) ? 1 : 0);
        if (delta != 0) {
          transaction.update(_label(entry.key), {
            'eventCount': (entry.value.data()!['eventCount'] as int) + delta,
            ...FirestoreWriteMetadata.forUpdate(),
          });
        }
      }
      transaction.update(ref, data);
      _store.writeOverrides(
        transaction,
        moved,
        expected.id,
        _store.overrideIds(snapshot.data()!),
        previousEvent: current,
      );
      if (owner != null) {
        changes = [
          _removed(expected.groupId, expected.id, data['version'] as int?),
          _saved(moved, expected.id, data),
        ];
      }
    });
    await _applyCacheChanges(owner, changes);
  }

  @override
  Future<List<String>> replaceCalendarEvent(
    CalendarEvent expected,
    CalendarEvent? replacement,
    CalendarEvent? following, {
    List<CalendarEvent> preservedEvents = const [],
  }) async {
    if (replacement != null &&
            (replacement.id != expected.id ||
                replacement.groupId != expected.groupId) ||
        following != null &&
            (following.id.isNotEmpty ||
                following.groupId != expected.groupId)) {
      throw ValidationException('系列の分割対象が不正です');
    }
    if (preservedEvents.any(
      (value) =>
          value.id.isNotEmpty ||
          value.groupId != expected.groupId ||
          value.recurrenceRule != null,
    )) {
      throw ValidationException('維持する個別予定が不正です');
    }
    if (replacement != null) validateCalendarRecurrence(replacement);
    if (following != null) validateCalendarRecurrence(following);
    final ref = _firestore.collection('calendar_events').doc(expected.id);
    final nextRef = following == null
        ? null
        : _firestore.collection('calendar_events').doc();
    final preservedRefs = preservedEvents
        .map((_) => _firestore.collection('calendar_events').doc())
        .toList();
    final preservedData = [
      for (var index = 0; index < preservedEvents.length; index++)
        _store.data(
          preservedEvents[index],
          preservedRefs[index].id,
          create: true,
        ),
    ];
    final owner = currentOwnerId?.call();
    List<CalendarEventCacheChange> changes = const [];
    await _firestore.runTransaction<void>((transaction) async {
      final current = await transaction.get(ref);
      FirestoreVersionCheck.requireMatch(current.data(), expected.version);
      if (!current.exists) {
        throw ValidationException('予定が変更されています。再読み込みしてからやり直してください');
      }
      final currentEvent = CalendarEventMapper.toEntity(
        await _store.read(current, transaction: transaction),
      );
      if (calendarEventContent(currentEvent) !=
          calendarEventContent(expected)) {
        throw ValidationException('予定が変更されています。再読み込みしてからやり直してください');
      }
      final before = _references(current.data()!);
      final head = replacement == null
          ? null
          : _store.data(
              replacement.copyWith(version: expected.version),
              ref.id,
              create: false,
            );
      final tail = following == null
          ? null
          : _store.data(following, nextRef!.id, create: true);
      final headRefs = head == null ? <String>{} : _references(head);
      final tailRefs = tail == null ? <String>{} : _references(tail);
      final preservedLabels = preservedData.map(_references).toList();
      final ids = {
        ...before,
        ...headRefs,
        ...tailRefs,
        ...preservedLabels.expand((value) => value),
      };
      final snapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final id in ids) {
        final label = await transaction.get(_label(id));
        if (!label.exists || label.data()!['groupId'] != expected.groupId) {
          throw ValidationException('同じグループの色ラベルを指定してください');
        }
        snapshots[id] = label;
      }
      for (final id in ids) {
        final delta =
            (headRefs.contains(id) ? 1 : 0) +
            (tailRefs.contains(id) ? 1 : 0) +
            preservedLabels.where((value) => value.contains(id)).length -
            (before.contains(id) ? 1 : 0);
        if (delta != 0) {
          transaction.update(_label(id), {
            'eventCount': (snapshots[id]!.data()!['eventCount'] as int) + delta,
            ...FirestoreWriteMetadata.forUpdate(),
          });
        }
      }
      _store.writeOverrides(
        transaction,
        replacement,
        ref.id,
        _store.overrideIds(current.data()!),
        previousEvent: currentEvent,
      );
      if (head == null) {
        transaction.delete(ref);
      } else {
        transaction.update(ref, head);
      }
      if (tail != null) {
        transaction.set(nextRef!, tail);
        _store.writeOverrides(transaction, following, nextRef.id, []);
      }
      for (var index = 0; index < preservedData.length; index++) {
        transaction.set(preservedRefs[index], preservedData[index]);
      }
      if (owner != null) {
        changes = [
          if (head != null)
            _saved(replacement!, ref.id, head)
          else
            _removed(expected.groupId, ref.id, expected.version),
          if (tail != null) _saved(following!, nextRef!.id, tail),
          for (var index = 0; index < preservedEvents.length; index++)
            _saved(
              preservedEvents[index],
              preservedRefs[index].id,
              preservedData[index],
            ),
        ];
      }
    });
    await _applyCacheChanges(owner, changes);
    return [
      if (nextRef != null) nextRef.id,
      ...preservedRefs.map((ref) => ref.id),
    ];
  }

  @override
  Future<String> saveCalendarEvent(CalendarEvent event) async {
    validateCalendarRecurrence(event);
    final ref = _firestore.collection('calendar_events').doc();
    final data = _store.data(event, ref.id, create: true);
    final owner = currentOwnerId?.call();
    final id = await _firestore.runTransaction((transaction) async {
      await _adjustLabels(transaction, event.groupId, {}, _references(data));
      transaction.set(ref, data);
      _store.writeOverrides(transaction, event, ref.id, []);
      return ref.id;
    });
    if (owner != null) {
      await _applyCacheChanges(owner, [_saved(event, id, data)]);
    }
    return id;
  }

  @override
  Future<void> updateCalendarEvent(CalendarEvent event) async {
    validateCalendarRecurrence(event);
    final ref = _firestore.collection('calendar_events').doc(event.id);
    final data = _store.data(event, ref.id, create: false);
    final owner = currentOwnerId?.call();
    await _firestore.runTransaction<void>((transaction) async {
      final existing = await transaction.get(ref);
      FirestoreVersionCheck.requireMatch(existing.data(), event.version);
      if (!existing.exists || existing.data()!['groupId'] != event.groupId) {
        throw ValidationException('更新する予定のグループは変更できません');
      }
      final previousIds = _store.overrideIds(existing.data()!);
      final previousEvent = previousIds.isEmpty
          ? null
          : CalendarEventMapper.toEntity(
              await _store.read(existing, transaction: transaction),
            );
      await _adjustLabels(
        transaction,
        event.groupId,
        _references(existing.data()!),
        _references(data),
      );
      transaction.update(ref, data);
      _store.writeOverrides(
        transaction,
        event,
        ref.id,
        previousIds,
        previousEvent: previousEvent,
      );
    });
    if (owner != null) {
      await _applyCacheChanges(owner, [_saved(event, ref.id, data)]);
    }
  }

  @override
  Future<void> deleteCalendarEvent(
    String eventId, {
    int? expectedVersion,
  }) async {
    final ref = _firestore.collection('calendar_events').doc(eventId);
    final owner = currentOwnerId?.call();
    List<CalendarEventCacheChange> changes = const [];
    await _firestore.runTransaction<void>((transaction) async {
      final existing = await transaction.get(ref);
      FirestoreVersionCheck.requireMatch(existing.data(), expectedVersion);
      await _adjustLabels(
        transaction,
        existing.data()!['groupId'] as String,
        _references(existing.data()!),
        {},
      );
      if (owner != null) {
        changes = [
          _removed(
            existing.data()!['groupId'] as String,
            ref.id,
            existing.data()!['version'] as int?,
          ),
        ];
      }
      transaction.delete(ref);
      _store.writeOverrides(
        transaction,
        null,
        ref.id,
        _store.overrideIds(existing.data()!),
      );
    });
    await _applyCacheChanges(owner, changes);
  }
}
