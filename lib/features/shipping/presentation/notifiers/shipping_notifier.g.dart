// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipping_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ShippingNotifier)
final shippingNotifierProvider = ShippingNotifierProvider._();

final class ShippingNotifierProvider
    extends $AsyncNotifierProvider<ShippingNotifier, ShippingAddress?> {
  ShippingNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shippingNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shippingNotifierHash();

  @$internal
  @override
  ShippingNotifier create() => ShippingNotifier();
}

String _$shippingNotifierHash() => r'4d44ed0015515a9929ac368e764665cd60df3043';

abstract class _$ShippingNotifier extends $AsyncNotifier<ShippingAddress?> {
  FutureOr<ShippingAddress?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ShippingAddress?>, ShippingAddress?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ShippingAddress?>, ShippingAddress?>,
              AsyncValue<ShippingAddress?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Read-only projection for other layers.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod-3.2.1/lib/src/core/async_value.dart:117 vs :551). An error
/// state has no data record, so this is false on error too.

@ProviderFor(isShippingValid)
final isShippingValidProvider = IsShippingValidProvider._();

/// Read-only projection for other layers.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod-3.2.1/lib/src/core/async_value.dart:117 vs :551). An error
/// state has no data record, so this is false on error too.

final class IsShippingValidProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Read-only projection for other layers.
  ///
  /// `hasValue` — not `value != null` — is the "loaded" test, because the value
  /// type is nullable: `AsyncValue.value` returns null both for loaded-null and
  /// for not-loaded, while `hasValue` reflects whether a data record exists at
  /// all (riverpod-3.2.1/lib/src/core/async_value.dart:117 vs :551). An error
  /// state has no data record, so this is false on error too.
  IsShippingValidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isShippingValidProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isShippingValidHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isShippingValid(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isShippingValidHash() => r'a86265e115b4d2513960fe3c54b199ed79a03b6d';
