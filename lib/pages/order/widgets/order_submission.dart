import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../features/payment/payment.dart';
import '../../../features/shipping/shipping.dart';
import '../../../shared/session/current_order.dart';

part 'order_submission.g.dart';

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
@riverpod
bool canSubmitOrder(Ref ref) {
  return ref.watch(isShippingValidProvider) &&
      ref.watch(isPaymentMethodValidProvider);
}

final submitOrderMutation = Mutation<void>(label: 'submitOrder');

/// Performs the submission.
///
/// Note it re-reads `canSubmitOrderProvider` rather than trusting the button:
/// the button's `canSubmit` is a UI affordance, and an affordance is never a
/// precondition. The duplicated check is intentional.
///
/// `dependencies: [currentOrderId]` is required because this provider reads
/// `currentOrderIdProvider` directly inside the returned closure.
/// `canSubmitOrder` is not scoped (see above), so it is not listed here.
@Riverpod(dependencies: [currentOrderId])
Future<void> Function() submitOrderAction(Ref ref) {
  return () async {
    if (!ref.read(canSubmitOrderProvider)) {
      throw StateError('Order is not ready to submit');
    }
    final orderId = ref.read(currentOrderIdProvider);
    // A real app calls an order repository here with plain data pulled from
    // the two features' public projections. It does NOT reach into either
    // feature's notifier.
    throw UnimplementedError('submit order $orderId');
  };
}
