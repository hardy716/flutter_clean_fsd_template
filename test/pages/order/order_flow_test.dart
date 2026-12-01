import 'package:flutter_clean_fsd_template/pages/order/order_page.dart';
import 'package:flutter_clean_fsd_template/shared/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _seededAddress = '12 Sejong-daero, Jung-gu, Seoul';

Future<void> _pumpOrderPage(WidgetTester tester, {required ApiClient client}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [apiClientProvider.overrideWithValue(client)],
      child: const MaterialApp(home: OrderPage(orderId: 'order-42')),
    ),
  );
}

/// The whole reference slice, end to end, against the fake transport.
///
/// This suite exists because the slice used to be unrunnable: `ApiClient`
/// threw on every call, so both notifiers settled into their error state and
/// the only thing the app could render was two failure messages and a
/// permanently disabled button. Nothing the standard documents was observable.
///
/// No `@Dependencies` here, unlike `order_page_test.dart`: that test reads
/// `currentOrderIdProvider` off the root container itself, while this one only
/// pumps `OrderPage`, which brings its own scope. `riverpod_lint`'s
/// `provider_dependencies` flags the annotation as unused if it is added.
void main() {
  testWidgets('loads both features and enables submission', (tester) async {
    await _pumpOrderPage(tester, client: ApiClient(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Order order-42'), findsOneWidget);
    expect(find.text(_seededAddress), findsOneWidget);
    expect(find.text('Visa ···· 4242'), findsOneWidget);

    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Place order'),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('a save keeps the current address on screen while it runs', (
    tester,
  ) async {
    // A real latency, so the in-flight window is observable at all.
    await _pumpOrderPage(
      tester,
      client: ApiClient(const Duration(milliseconds: 40)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '99 New Street');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pump();

    // This is the claim docs/conventions.md makes about writes going through a
    // Mutation: the
    // value does NOT disappear behind a spinner. The old address is still
    // rendered while the save is pending.
    expect(find.text(_seededAddress), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('99 New Street'), findsOneWidget);
    expect(find.text(_seededAddress), findsNothing);
  });

  testWidgets('submitting reports success', (tester) async {
    await _pumpOrderPage(tester, client: ApiClient(Duration.zero));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Place order'));
    await tester.pumpAndSettle();

    expect(find.text('Order placed'), findsOneWidget);
  });

  testWidgets('a transport failure surfaces as a domain failure with a retry', (
    tester,
  ) async {
    await _pumpOrderPage(tester, client: ApiClient.empty());
    await tester.pumpAndSettle();

    // The message is the domain failure, not ApiException — data/ mapped it.
    expect(find.textContaining('ShippingFailure'), findsOneWidget);
    expect(find.textContaining('PaymentFailure'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // And nothing can be submitted in that state.
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Place order'),
    );
    expect(button.onPressed, isNull);
  });
}
