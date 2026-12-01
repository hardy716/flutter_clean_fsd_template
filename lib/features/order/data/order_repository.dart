import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/network/api_client.dart';
import '../domain/entities/order_request.dart';

part 'order_repository.g.dart';

/// Thrown for order failures the domain can act on.
class OrderFailure implements Exception {
  const OrderFailure(this.message);
  final String message;

  @override
  String toString() => 'OrderFailure: $message';
}

/// The error-mapping boundary for placing an order: [ApiException] is caught
/// here and never escapes `data/`.
class OrderRepository {
  OrderRepository(this._client);

  final ApiClient _client;

  Future<void> submit(OrderRequest request) async {
    try {
      await _client.postJson('/orders', {
        'order_id': request.orderId,
        'address_id': request.addressId,
        'payment_method_id': request.paymentMethodId,
      });
    } on ApiException catch (e) {
      throw OrderFailure('Could not place the order: ${e.message}');
    }
  }
}

@riverpod
OrderRepository orderRepository(Ref ref) =>
    OrderRepository(ref.watch(apiClientProvider));
