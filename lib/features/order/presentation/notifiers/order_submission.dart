import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/session/current_order.dart';
import '../../../payment/payment.dart';
import '../../../shipping/shipping.dart';
import '../../data/order_repository.dart';
import '../../domain/entities/order_request.dart';

part 'order_submission.g.dart';

/// Placing an order is a **business operation that spans two features**, so it
/// lives in a feature of its own rather than in the page that happens to show
/// the button.
///
/// This replaces an earlier arrangement where the operation lived in
/// `pages/order/widgets/`. That kept the feature graph free of a
/// `order -> shipping` edge, but it put a reusable business rule somewhere
/// only one route could reach: quick-order, re-order and a background retry
/// would each have had to duplicate it, and the page's fan-out grew with every
/// rule added. An acyclic graph is not the same thing as low coupling.
///
/// The edges this introduces are `order -> shipping` and `order -> payment`.
/// Two edges, no cycle. If `payment` ever needs the order total the graph
/// closes and `test/architecture/dependency_rule_test.dart` fails on the
/// commit that does it, naming the cycle — which is what the test is for.
/// Avoiding the edge pre-emptively was paying a real cost to dodge a
/// hypothetical one the suite already catches.
///
/// It reads both features through their **barrels** — the read-only value
/// projections, never their notifiers.
final submitOrderMutation = Mutation<void>(label: 'submitOrder');

/// `dependencies: [currentOrderId]` is required because the returned closure
/// reads `currentOrderIdProvider` directly.
@Riverpod(dependencies: [currentOrderId])
Future<void> Function() submitOrderAction(Ref ref) {
  return () async {
    // The real precondition, checked against the values themselves rather
    // than against the button's enabled flag. An affordance is never a
    // precondition: the button may be stale, disabled for an unrelated
    // reason, or bypassed entirely by a test or a deep link.
    final address = ref.read(shippingAddressProvider);
    final method = ref.read(paymentMethodProvider);
    if (address == null || method == null) {
      throw StateError('Order is not ready to submit');
    }

    await ref
        .read(orderRepositoryProvider)
        .submit(
          OrderRequest(
            orderId: ref.read(currentOrderIdProvider),
            addressId: address.id,
            paymentMethodId: method.id,
          ),
        );
  };
}
