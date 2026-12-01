import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/network/api_client.dart';
import '../domain/entities/payment_method.dart';

part 'payment_repository.g.dart';

class PaymentFailure implements Exception {
  const PaymentFailure(this.message);
  final String message;

  @override
  String toString() => 'PaymentFailure: $message';
}

class PaymentRepository {
  PaymentRepository(this._client);

  final ApiClient _client;

  Future<PaymentMethod?> defaultMethod() async {
    try {
      final json = await _client.getJson('/payment/default');
      if (json.isEmpty) return null;
      return PaymentMethod(
        id: json['id']! as String,
        label: json['label']! as String,
      );
    } on ApiException catch (e) {
      throw PaymentFailure('Could not load the payment method: ${e.message}');
    }
  }
}

@riverpod
PaymentRepository paymentRepository(Ref ref) =>
    PaymentRepository(ref.watch(apiClientProvider));
