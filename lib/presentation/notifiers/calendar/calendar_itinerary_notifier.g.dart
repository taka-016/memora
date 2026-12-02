// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_itinerary_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CalendarItineraryNotifier)
final calendarItineraryNotifierProvider = CalendarItineraryNotifierFamily._();

final class CalendarItineraryNotifierProvider
    extends $NotifierProvider<CalendarItineraryNotifier, CalendarState> {
  CalendarItineraryNotifierProvider._({
    required CalendarItineraryNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'calendarItineraryNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarItineraryNotifierHash();

  @override
  String toString() {
    return r'calendarItineraryNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CalendarItineraryNotifier create() => CalendarItineraryNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarItineraryNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarItineraryNotifierHash() =>
    r'f98408461457b12afb00e371d1a689a0d2b0bbc5';

final class CalendarItineraryNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          CalendarItineraryNotifier,
          CalendarState,
          CalendarState,
          CalendarState,
          String
        > {
  CalendarItineraryNotifierFamily._()
    : super(
        retry: null,
        name: r'calendarItineraryNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CalendarItineraryNotifierProvider call(String groupId) =>
      CalendarItineraryNotifierProvider._(argument: groupId, from: this);

  @override
  String toString() => r'calendarItineraryNotifierProvider';
}

abstract class _$CalendarItineraryNotifier extends $Notifier<CalendarState> {
  late final _$args = ref.$arg as String;
  String get groupId => _$args;

  CalendarState build(String groupId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CalendarState, CalendarState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CalendarState, CalendarState>,
              CalendarState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
