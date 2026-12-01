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

/// Same `hasValue` reasoning as `isShippingValidProvider`.

@ProviderFor(isPaymentMethodValid)
final isPaymentMethodValidProvider = IsPaymentMethodValidProvider._();

/// Same `hasValue` reasoning as `isShippingValidProvider`.

final class IsPaymentMethodValidProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Same `hasValue` reasoning as `isShippingValidProvider`.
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
    r'12b1976e418f03572876ec6635e73d0a1c490515';
