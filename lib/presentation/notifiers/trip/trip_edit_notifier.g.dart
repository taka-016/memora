// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_edit_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TripEditNotifier)
final tripEditNotifierProvider = TripEditNotifierFamily._();

final class TripEditNotifierProvider
    extends $NotifierProvider<TripEditNotifier, TripEditState> {
  TripEditNotifierProvider._({
    required TripEditNotifierFamily super.from,
    required (Object, TripEntryDto) super.argument,
  }) : super(
         retry: null,
         name: r'tripEditNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tripEditNotifierHash();

  @override
  String toString() {
    return r'tripEditNotifierProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TripEditNotifier create() => TripEditNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TripEditState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TripEditState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TripEditNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tripEditNotifierHash() => r'9b1b65b540aa87dc6bf3f6fb3ab20a59562a0c6d';

final class TripEditNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          TripEditNotifier,
          TripEditState,
          TripEditState,
          TripEditState,
          (Object, TripEntryDto)
        > {
  TripEditNotifierFamily._()
    : super(
        retry: null,
        name: r'tripEditNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TripEditNotifierProvider call(Object session, TripEntryDto initialTrip) =>
      TripEditNotifierProvider._(argument: (session, initialTrip), from: this);

  @override
  String toString() => r'tripEditNotifierProvider';
}

abstract class _$TripEditNotifier extends $Notifier<TripEditState> {
  late final _$args = ref.$arg as (Object, TripEntryDto);
  Object get session => _$args.$1;
  TripEntryDto get initialTrip => _$args.$2;

  TripEditState build(Object session, TripEntryDto initialTrip);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TripEditState, TripEditState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TripEditState, TripEditState>,
              TripEditState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
