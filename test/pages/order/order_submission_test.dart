import 'package:flutter_clean_fsd_template/features/payment/data/payment_repository.dart';
import 'package:flutter_clean_fsd_template/features/payment/payment.dart';
import 'package:flutter_clean_fsd_template/features/payment/presentation/notifiers/payment_notifier.dart';
import 'package:flutter_clean_fsd_template/features/shipping/data/shipping_repository.dart';
import 'package:flutter_clean_fsd_template/features/shipping/presentation/notifiers/shipping_notifier.dart';
import 'package:flutter_clean_fsd_template/features/shipping/shipping.dart';
import 'package:flutter_clean_fsd_template/pages/order/widgets/order_submission.dart';
import 'package:flutter_clean_fsd_template/shared/session/current_order.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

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

ProviderContainer _container({
  ShippingAddress? address,
  PaymentMethod? method,
}) {
  final container = ProviderContainer(
    overrides: [
      currentOrderIdProvider.overrideWithValue('order-42'),
      shippingRepositoryProvider.overrideWithValue(_Shipping(address)),
      paymentRepositoryProvider.overrideWithValue(_Payment(method)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Waits for both independent async notifiers to settle. A single
/// `Future.delayed(Duration.zero)` is not reliable here — it can resolve
/// before both of two independent async chains have completed, since each
/// is its own number of microtask hops.
Future<void> _settle(ProviderContainer container) async {
  await container.read(shippingNotifierProvider.future);
  await container.read(paymentNotifierProvider.future);
}

void main() {
  test('canSubmit is false when shipping is missing', () async {
    final container = _container(address: null, method: _card);
    container.listen(canSubmitOrderProvider, (_, _) {});
    await _settle(container);
    expect(container.read(canSubmitOrderProvider), isFalse);
  });

  test('canSubmit is false when payment is missing', () async {
    final container = _container(address: _address, method: null);
    container.listen(canSubmitOrderProvider, (_, _) {});
    await _settle(container);
    expect(container.read(canSubmitOrderProvider), isFalse);
  });

  test('canSubmit is true when both features are satisfied', () async {
    final container = _container(address: _address, method: _card);
    container.listen(canSubmitOrderProvider, (_, _) {});
    await _settle(container);
    expect(container.read(canSubmitOrderProvider), isTrue);
  });
}
