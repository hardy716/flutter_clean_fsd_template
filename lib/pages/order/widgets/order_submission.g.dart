// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_submission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Cross-feature coordination state for the order page.
///
/// This lives in `pages/order/widgets/`, not in a `features/order`: a
/// provider that reads two independent features belongs to the thing that
/// assembles them.
///
/// `features/order` would be legal here — `features/order -> features/shipping`
/// and `features/order -> features/payment` are two edges and no cycle — but
/// it is not preferred. The moment `payment` needs the order total, the
/// graph closes into a cycle and the architecture test fails on code that
/// was fine the day it was written (the classic case being `cart <-> coupon`).
/// Hoisting to the assembly layer avoids ever reaching that edge.
///
/// This provider does NOT declare `dependencies: [currentOrderId]` — it never
/// reads `currentOrderIdProvider` directly, only the two features' unscoped
/// read-only projections, so it is not itself scoped.
/// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
/// dependency, which caught this.

@ProviderFor(canSubmitOrder)
final canSubmitOrderProvider = CanSubmitOrderProvider._();

/// Cross-feature coordination state for the order page.
///
/// This lives in `pages/order/widgets/`, not in a `features/order`: a
/// provider that reads two independent features belongs to the thing that
/// assembles them.
///
/// `features/order` would be legal here — `features/order -> features/shipping`
/// and `features/order -> features/payment` are two edges and no cycle — but
/// it is not preferred. The moment `payment` needs the order total, the
/// graph closes into a cycle and the architecture test fails on code that
/// was fine the day it was written (the classic case being `cart <-> coupon`).
/// Hoisting to the assembly layer avoids ever reaching that edge.
///
/// This provider does NOT declare `dependencies: [currentOrderId]` — it never
/// reads `currentOrderIdProvider` directly, only the two features' unscoped
/// read-only projections, so it is not itself scoped.
/// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
/// dependency, which caught this.

final class CanSubmitOrderProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Cross-feature coordination state for the order page.
  ///
  /// This lives in `pages/order/widgets/`, not in a `features/order`: a
  /// provider that reads two independent features belongs to the thing that
  /// assembles them.
  ///
  /// `features/order` would be legal here — `features/order -> features/shipping`
  /// and `features/order -> features/payment` are two edges and no cycle — but
  /// it is not preferred. The moment `payment` needs the order total, the
  /// graph closes into a cycle and the architecture test fails on code that
  /// was fine the day it was written (the classic case being `cart <-> coupon`).
  /// Hoisting to the assembly layer avoids ever reaching that edge.
  ///
  /// This provider does NOT declare `dependencies: [currentOrderId]` — it never
  /// reads `currentOrderIdProvider` directly, only the two features' unscoped
  /// read-only projections, so it is not itself scoped.
  /// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
  /// dependency, which caught this.
  CanSubmitOrderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canSubmitOrderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canSubmitOrderHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return canSubmitOrder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$canSubmitOrderHash() => r'28b4c7ee0570f62a795e72c824315e300ed758f9';

/// Performs the submission.
///
/// Note it re-reads `canSubmitOrderProvider` rather than trusting the button:
/// the button's `canSubmit` is a UI affordance, and an affordance is never a
/// precondition. The duplicated check is intentional.
///
/// `dependencies: [currentOrderId]` is required because this provider reads
/// `currentOrderIdProvider` directly inside the returned closure.
/// `canSubmitOrder` is not scoped (see above), so it is not listed here.

@ProviderFor(submitOrderAction)
final submitOrderActionProvider = SubmitOrderActionProvider._();

/// Performs the submission.
///
/// Note it re-reads `canSubmitOrderProvider` rather than trusting the button:
/// the button's `canSubmit` is a UI affordance, and an affordance is never a
/// precondition. The duplicated check is intentional.
///
/// `dependencies: [currentOrderId]` is required because this provider reads
/// `currentOrderIdProvider` directly inside the returned closure.
/// `canSubmitOrder` is not scoped (see above), so it is not listed here.

final class SubmitOrderActionProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// Performs the submission.
  ///
  /// Note it re-reads `canSubmitOrderProvider` rather than trusting the button:
  /// the button's `canSubmit` is a UI affordance, and an affordance is never a
  /// precondition. The duplicated check is intentional.
  ///
  /// `dependencies: [currentOrderId]` is required because this provider reads
  /// `currentOrderIdProvider` directly inside the returned closure.
  /// `canSubmitOrder` is not scoped (see above), so it is not listed here.
  SubmitOrderActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submitOrderActionProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[currentOrderIdProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          SubmitOrderActionProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = currentOrderIdProvider;

  @override
  String debugGetCreateSourceHash() => _$submitOrderActionHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return submitOrderAction(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$submitOrderActionHash() => r'e1bdb42157ef06c71f97261a74a0b29b77640e1f';
