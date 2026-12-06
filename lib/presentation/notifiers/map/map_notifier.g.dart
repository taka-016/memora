// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MapNotifier)
final mapNotifierProvider = MapNotifierFamily._();

final class MapNotifierProvider
    extends $NotifierProvider<MapNotifier, MapState> {
  MapNotifierProvider._({
    required MapNotifierFamily super.from,
    required MemberDto super.argument,
  }) : super(
         retry: null,
         name: r'mapNotifierProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mapNotifierHash();

  @override
  String toString() {
    return r'mapNotifierProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MapNotifier create() => MapNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MapState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MapState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MapNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mapNotifierHash() => r'7ebe235569761e548dbc82169d153bb780cabb27';

final class MapNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          MapNotifier,
          MapState,
          MapState,
          MapState,
          MemberDto
        > {
  MapNotifierFamily._()
    : super(
        retry: null,
        name: r'mapNotifierProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MapNotifierProvider call(MemberDto currentMember) =>
      MapNotifierProvider._(argument: currentMember, from: this);

  @override
  String toString() => r'mapNotifierProvider';
}

abstract class _$MapNotifier extends $Notifier<MapState> {
  late final _$args = ref.$arg as MemberDto;
  MemberDto get currentMember => _$args;

  MapState build(MemberDto currentMember);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MapState, MapState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MapState, MapState>,
              MapState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
