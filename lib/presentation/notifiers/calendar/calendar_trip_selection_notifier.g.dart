// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_trip_selection_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CalendarTripSelectionNotifier)
final calendarTripSelectionNotifierProvider =
    CalendarTripSelectionNotifierFamily._();

final class CalendarTripSelectionNotifierProvider
    extends
        $NotifierProvider<
          CalendarTripSelectionNotifier,
          CalendarTripSelectionState
        > {
  CalendarTripSelectionNotifierProvider._({
    required CalendarTripSelectionNotifierFamily super.from,
    required Object super.argument,
  }) : super(
         retry: null,
         name: r'calendarTripSelectionNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarTripSelectionNotifierHash();

  @override
  String toString() {
    return r'calendarTripSelectionNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CalendarTripSelectionNotifier create() => CalendarTripSelectionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarTripSelectionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarTripSelectionState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarTripSelectionNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarTripSelectionNotifierHash() =>
    r'4a4ca36cd772913303e8bb78a8e41d9e34508c28';

final class CalendarTripSelectionNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          CalendarTripSelectionNotifier,
          CalendarTripSelectionState,
          CalendarTripSelectionState,
          CalendarTripSelectionState,
          Object
        > {
  CalendarTripSelectionNotifierFamily._()
    : super(
        retry: null,
        name: r'calendarTripSelectionNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CalendarTripSelectionNotifierProvider call(Object session) =>
      CalendarTripSelectionNotifierProvider._(argument: session, from: this);

  @override
  String toString() => r'calendarTripSelectionNotifierProvider';
}

abstract class _$CalendarTripSelectionNotifier
    extends $Notifier<CalendarTripSelectionState> {
  late final _$args = ref.$arg as Object;
  Object get session => _$args;

  CalendarTripSelectionState build(Object session);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<CalendarTripSelectionState, CalendarTripSelectionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                CalendarTripSelectionState,
                CalendarTripSelectionState
              >,
              CalendarTripSelectionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
