import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../../features/payment/payment.dart';
import '../../features/shipping/shipping.dart';
import '../../shared/session/current_order.dart';
import 'widgets/order_submission.dart';
import 'widgets/order_submit_button.dart';

/// Route-level assembly for the order screen.
///
/// Two things this page does, and nothing else:
/// 1. Scopes the route parameter so order-scoped providers can read it
///    without every widget taking an `orderId` constructor argument
///    (README.md §8, route parameters as scoped providers).
/// 2. Lays out self-contained feature blocks and the cross-feature controller.
///
/// It never `ref.watch`es a feature's business state to build its own layout.
class OrderPage extends StatelessWidget {
  const OrderPage({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [currentOrderIdProvider.overrideWithValue(orderId)],
      child: const _OrderBody(),
    );
  }
}

/// `@Dependencies` tells the linter this subtree reads a scoped provider, so
/// using it outside a matching `ProviderScope` is a warning
/// (riverpod_annotation-4.0.2/lib/experimental/scope.dart:36-54).
///
/// Lists `submitOrderAction` too: `OrderSubmitButton`, built below, reads
/// `submitOrderActionProvider` (itself scoped on `currentOrderId`), and
/// `riverpod_lint` requires every scoped provider reached transitively from
/// this subtree to be declared here, not just the one read directly.
@Dependencies([currentOrderId, submitOrderAction])
class _OrderBody extends StatelessWidget {
  const _OrderBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer(
          builder: (context, ref, _) =>
              Text('Order ${ref.watch(currentOrderIdProvider)}'),
        ),
      ),
      body: const SingleChildScrollView(
        child: Column(
          children: [
            ShippingAddressSection(),
            Divider(),
            PaymentMethodSection(),
            Divider(),
          ],
        ),
      ),
      bottomNavigationBar: const OrderSubmitButton(),
    );
  }
}
