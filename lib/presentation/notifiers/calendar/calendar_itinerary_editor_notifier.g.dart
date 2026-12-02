// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_itinerary_editor_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CalendarItineraryEditorNotifier)
final calendarItineraryEditorNotifierProvider =
    CalendarItineraryEditorNotifierFamily._();

final class CalendarItineraryEditorNotifierProvider
    extends
        $NotifierProvider<
          CalendarItineraryEditorNotifier,
          CalendarItineraryEditorState
        > {
  CalendarItineraryEditorNotifierProvider._({
    required CalendarItineraryEditorNotifierFamily super.from,
    required (String, String, String?, DateTime) super.argument,
  }) : super(
         retry: null,
         name: r'calendarItineraryEditorNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarItineraryEditorNotifierHash();

  @override
  String toString() {
    return r'calendarItineraryEditorNotifierProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CalendarItineraryEditorNotifier create() => CalendarItineraryEditorNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarItineraryEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarItineraryEditorState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarItineraryEditorNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarItineraryEditorNotifierHash() =>
    r'bbfec940b7270f61abae86867819fdc2c8ad5758';

final class CalendarItineraryEditorNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          CalendarItineraryEditorNotifier,
          CalendarItineraryEditorState,
          CalendarItineraryEditorState,
          CalendarItineraryEditorState,
          (String, String, String?, DateTime)
        > {
  CalendarItineraryEditorNotifierFamily._()
    : super(
        retry: null,
        name: r'calendarItineraryEditorNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CalendarItineraryEditorNotifierProvider call(
    String groupId,
    String tripId,
    String? itemId,
    DateTime date,
  ) => CalendarItineraryEditorNotifierProvider._(
    argument: (groupId, tripId, itemId, date),
    from: this,
  );

  @override
  String toString() => r'calendarItineraryEditorNotifierProvider';
}

abstract class _$CalendarItineraryEditorNotifier
    extends $Notifier<CalendarItineraryEditorState> {
  late final _$args = ref.$arg as (String, String, String?, DateTime);
  String get groupId => _$args.$1;
  String get tripId => _$args.$2;
  String? get itemId => _$args.$3;
  DateTime get date => _$args.$4;

  CalendarItineraryEditorState build(
    String groupId,
    String tripId,
    String? itemId,
    DateTime date,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<CalendarItineraryEditorState, CalendarItineraryEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                CalendarItineraryEditorState,
                CalendarItineraryEditorState
              >,
              CalendarItineraryEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, _$args.$2, _$args.$3, _$args.$4),
    );
  }
}
