// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StoreManager)
final storeManagerProvider = StoreManagerProvider._();

final class StoreManagerProvider
    extends $AsyncNotifierProvider<StoreManager, StoreState> {
  StoreManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storeManagerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storeManagerHash();

  @$internal
  @override
  StoreManager create() => StoreManager();
}

String _$storeManagerHash() => r'ee9c005bfba5f3a2d0951f8a14ef3d0855c16b7f';

abstract class _$StoreManager extends $AsyncNotifier<StoreState> {
  FutureOr<StoreState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<StoreState>, StoreState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StoreState>, StoreState>,
              AsyncValue<StoreState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
