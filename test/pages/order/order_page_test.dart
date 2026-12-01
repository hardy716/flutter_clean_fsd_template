import 'package:flutter_clean_fsd_template/pages/order/order_page.dart';
import 'package:flutter_clean_fsd_template/shared/network/api_client.dart';
import 'package:flutter_clean_fsd_template/shared/session/current_order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

@Dependencies([currentOrderId])
void main() {
  testWidgets('OrderPage scopes the route parameter for its subtree', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        // Zero latency, or the fake client's `Future.delayed` outlives the
        // widget tree and the test fails on a pending timer instead of on its
        // own assertion. This is the reason `ApiClient` takes a latency at all.
        overrides: [
          apiClientProvider.overrideWithValue(ApiClient(Duration.zero)),
        ],
        child: const MaterialApp(home: OrderPage(orderId: 'order-42')),
      ),
    );
    await tester.pumpAndSettle();

    // tester.container() with no argument requires exactly one ProviderScope
    // in the tree, but OrderPage always wraps itself in its own scope — so
    // there are two (this outer one plus OrderPage's inner one) and the
    // no-arg form throws "Too many elements". Target the outer, root scope
    // explicitly via an ancestor of OrderPage's own ProviderScope.
    final rootContainer = tester.container(of: find.byType(MaterialApp));
    // Reading an unimplemented scoped provider on the ROOT container throws
    // rather than returning a different value — confirmed by running this
    // test. The point of the assertion stands either way: the override in
    // OrderPage's ProviderScope is scoped to its subtree, not global.
    expect(() => rootContainer.read(currentOrderIdProvider), throwsA(anything));

    expect(find.text('Order order-42'), findsOneWidget);
  });
}
