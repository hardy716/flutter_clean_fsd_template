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

/// The saved address, or null when there is nothing usable yet.
///
/// This is the read-only value other layers get. The notifier itself stays
/// private, so nobody outside the feature can write through it.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod 3.5.0 `lib/src/core/async_value.dart:117`, against the `value`
/// getter documented at `:551`). An error state has no data record, so this is
/// null on error too.

@ProviderFor(shippingAddress)
final shippingAddressProvider = ShippingAddressProvider._();

/// The saved address, or null when there is nothing usable yet.
///
/// This is the read-only value other layers get. The notifier itself stays
/// private, so nobody outside the feature can write through it.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod 3.5.0 `lib/src/core/async_value.dart:117`, against the `value`
/// getter documented at `:551`). An error state has no data record, so this is
/// null on error too.

final class ShippingAddressProvider
    extends
        $FunctionalProvider<
          ShippingAddress?,
          ShippingAddress?,
          ShippingAddress?
        >
    with $Provider<ShippingAddress?> {
  /// The saved address, or null when there is nothing usable yet.
  ///
  /// This is the read-only value other layers get. The notifier itself stays
  /// private, so nobody outside the feature can write through it.
  ///
  /// `hasValue` — not `value != null` — is the "loaded" test, because the value
  /// type is nullable: `AsyncValue.value` returns null both for loaded-null and
  /// for not-loaded, while `hasValue` reflects whether a data record exists at
  /// all (riverpod 3.5.0 `lib/src/core/async_value.dart:117`, against the `value`
  /// getter documented at `:551`). An error state has no data record, so this is
  /// null on error too.
  ShippingAddressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shippingAddressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shippingAddressHash();

  @$internal
  @override
  $ProviderElement<ShippingAddress?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShippingAddress? create(Ref ref) {
    return shippingAddress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShippingAddress? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShippingAddress?>(value),
    );
  }
}

String _$shippingAddressHash() => r'6e28af585b156b4684913989da0fef18c96ff680';

/// Whether the order may proceed on shipping grounds.

@ProviderFor(isShippingValid)
final isShippingValidProvider = IsShippingValidProvider._();

/// Whether the order may proceed on shipping grounds.

final class IsShippingValidProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the order may proceed on shipping grounds.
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

String _$isShippingValidHash() => r'9ba3ca7ef996b25c04baa14aa665b7bd9322dbbc';
