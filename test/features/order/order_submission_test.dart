import 'package:flutter_clean_fsd_template/features/order/data/order_repository.dart';
import 'package:flutter_clean_fsd_template/features/order/order.dart';
import 'package:flutter_clean_fsd_template/features/payment/data/payment_repository.dart';
import 'package:flutter_clean_fsd_template/features/payment/payment.dart';
import 'package:flutter_clean_fsd_template/features/payment/presentation/notifiers/payment_notifier.dart';
import 'package:flutter_clean_fsd_template/features/shipping/data/shipping_repository.dart';
import 'package:flutter_clean_fsd_template/features/shipping/presentation/notifiers/shipping_notifier.dart';
import 'package:flutter_clean_fsd_template/features/shipping/shipping.dart';
import 'package:flutter_clean_fsd_template/shared/session/current_order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

const _address = ShippingAddress(
  id: 'a1',
  recipient: 'Hardy',
  line1: '1 Example St',
  postalCode: '00000',
);
const _card = PaymentMethod(id: 'p1', label: 'Visa ••4242');

class _Shipping implements ShippingRepository {
  _Shipping(this.address);
  final ShippingAddress? address;

  @override
  Future<ShippingAddress?> defaultAddress() async => address;

  @override
  Future<void> save(ShippingAddress a) async {}
}

class _Payment implements PaymentRepository {
  _Payment(this.method);
  final PaymentMethod? method;

  @override
  Future<PaymentMethod?> defaultMethod() async => method;
}

class _RecordingOrders implements OrderRepository {
  final List<OrderRequest> submitted = [];

  @override
  Future<void> submit(OrderRequest request) async => submitted.add(request);
}

class _FailingOrders implements OrderRepository {
  @override
  Future<void> submit(OrderRequest request) async =>
      throw const OrderFailure('gateway declined');
}

ProviderContainer _container({
  ShippingAddress? address,
  PaymentMethod? method,
  required OrderRepository orders,
}) {
  final container = ProviderContainer(
    overrides: [
      currentOrderIdProvider.overrideWithValue('order-42'),
      shippingRepositoryProvider.overrideWithValue(_Shipping(address)),
      paymentRepositoryProvider.overrideWithValue(_Payment(method)),
      orderRepositoryProvider.overrideWithValue(orders),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle(ProviderContainer container) async {
  await container.read(shippingNotifierProvider.future);
  await container.read(paymentNotifierProvider.future);
}

/// `submitOrderActionProvider` is scoped on `currentOrderId`, so every reader
/// has to declare it — `riverpod_lint`'s
/// `scoped_providers_should_specify_dependencies` covers tests too.
@Dependencies([submitOrderAction])
void main() {
  test('submits the ids from both features plus the scoped order id', () async {
    final orders = _RecordingOrders();
    final container = _container(
      address: _address,
      method: _card,
      orders: orders,
    );
    await _settle(container);

    await container.read(submitOrderActionProvider)();

    expect(orders.submitted, hasLength(1));
    expect(
      orders.submitted.single,
      const OrderRequest(
        orderId: 'order-42',
        addressId: 'a1',
        paymentMethodId: 'p1',
      ),
    );
  });

  test('refuses to submit when shipping is missing, without calling the '
      'repository', () async {
    final orders = _RecordingOrders();
    final container = _container(address: null, method: _card, orders: orders);
    await _settle(container);

    // The precondition is checked against the values, not against the
    // button's enabled flag — so it holds even when nothing drew a button.
    await expectLater(
      container.read(submitOrderActionProvider)(),
      throwsA(isA<StateError>()),
    );
    expect(orders.submitted, isEmpty);
  });

  test('refuses to submit when payment is missing', () async {
    final orders = _RecordingOrders();
    final container = _container(
      address: _address,
      method: null,
      orders: orders,
    );
    await _settle(container);

    await expectLater(
      container.read(submitOrderActionProvider)(),
      throwsA(isA<StateError>()),
    );
    expect(orders.submitted, isEmpty);
  });

  test('a repository failure surfaces as OrderFailure', () async {
    final container = _container(
      address: _address,
      method: _card,
      orders: _FailingOrders(),
    );
    await _settle(container);

    await expectLater(
      container.read(submitOrderActionProvider)(),
      throwsA(isA<OrderFailure>()),
    );
  });
}
