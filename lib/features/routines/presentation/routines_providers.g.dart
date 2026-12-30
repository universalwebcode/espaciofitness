// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routines_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(routinesRepository)
final routinesRepositoryProvider = RoutinesRepositoryProvider._();

final class RoutinesRepositoryProvider
    extends
        $FunctionalProvider<
          RoutinesRepository,
          RoutinesRepository,
          RoutinesRepository
        >
    with $Provider<RoutinesRepository> {
  RoutinesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinesRepositoryHash();

  @$internal
  @override
  $ProviderElement<RoutinesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RoutinesRepository create(Ref ref) {
    return routinesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutinesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutinesRepository>(value),
    );
  }
}

String _$routinesRepositoryHash() =>
    r'c6c02b84008cb2a95953d04aa58ca47678553b66';

@ProviderFor(routinesCache)
final routinesCacheProvider = RoutinesCacheProvider._();

final class RoutinesCacheProvider
    extends $FunctionalProvider<RoutinesCache, RoutinesCache, RoutinesCache>
    with $Provider<RoutinesCache> {
  RoutinesCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinesCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinesCacheHash();

  @$internal
  @override
  $ProviderElement<RoutinesCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RoutinesCache create(Ref ref) {
    return routinesCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutinesCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutinesCache>(value),
    );
  }
}

String _$routinesCacheHash() => r'a7b717f28b6945903158f90d025f5408aa1cecb8';

@ProviderFor(RoutinesListController)
final routinesListControllerProvider = RoutinesListControllerProvider._();

final class RoutinesListControllerProvider
    extends $NotifierProvider<RoutinesListController, RoutinesListState> {
  RoutinesListControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routinesListControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routinesListControllerHash();

  @$internal
  @override
  RoutinesListController create() => RoutinesListController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutinesListState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutinesListState>(value),
    );
  }
}

String _$routinesListControllerHash() =>
    r'b075ccac05df5c041a7ba82523694c726afcbec7';

abstract class _$RoutinesListController extends $Notifier<RoutinesListState> {
  RoutinesListState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RoutinesListState, RoutinesListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RoutinesListState, RoutinesListState>,
              RoutinesListState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
