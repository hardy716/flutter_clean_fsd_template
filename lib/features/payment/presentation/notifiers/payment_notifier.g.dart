// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PaymentNotifier)
final paymentNotifierProvider = PaymentNotifierProvider._();

final class PaymentNotifierProvider
    extends $AsyncNotifierProvider<PaymentNotifier, PaymentMethod?> {
  PaymentNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentNotifierHash();

  @$internal
  @override
  PaymentNotifier create() => PaymentNotifier();
}

String _$paymentNotifierHash() => r'0b9a910713d9bf0836db7200606b209884e6bf13';

abstract class _$PaymentNotifier extends $AsyncNotifier<PaymentMethod?> {
  FutureOr<PaymentMethod?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<PaymentMethod?>, PaymentMethod?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<PaymentMethod?>, PaymentMethod?>,
              AsyncValue<PaymentMethod?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The selected method, or null when there is nothing usable yet.
/// Same `hasValue` reasoning as `shippingAddressProvider`.

@ProviderFor(paymentMethod)
final paymentMethodProvider = PaymentMethodProvider._();

/// The selected method, or null when there is nothing usable yet.
/// Same `hasValue` reasoning as `shippingAddressProvider`.

final class PaymentMethodProvider
    extends $FunctionalProvider<PaymentMethod?, PaymentMethod?, PaymentMethod?>
    with $Provider<PaymentMethod?> {
  /// The selected method, or null when there is nothing usable yet.
  /// Same `hasValue` reasoning as `shippingAddressProvider`.
  PaymentMethodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentMethodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentMethodHash();

  @$internal
  @override
  $ProviderElement<PaymentMethod?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PaymentMethod? create(Ref ref) {
    return paymentMethod(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaymentMethod? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaymentMethod?>(value),
    );
  }
}

String _$paymentMethodHash() => r'f500250a11364e5a4a6502ac8ff6677d7f1248bb';

/// Whether the order may proceed on payment grounds.

@ProviderFor(isPaymentMethodValid)
final isPaymentMethodValidProvider = IsPaymentMethodValidProvider._();

/// Whether the order may proceed on payment grounds.

final class IsPaymentMethodValidProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the order may proceed on payment grounds.
  IsPaymentMethodValidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isPaymentMethodValidProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isPaymentMethodValidHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isPaymentMethodValid(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isPaymentMethodValidHash() =>
    r'b1f9629683b47f9a8ce255873a158b693fb6a8ed';
