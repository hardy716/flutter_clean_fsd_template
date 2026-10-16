import '../../../shared/network/api_client.dart';
import '../domain/entities/shipping_address.dart';

/// Talks to the transport. The only layer allowed to see [ApiException].
class ShippingRemoteDataSource {
  const ShippingRemoteDataSource(this._client);

  final ApiClient _client;

  Future<ShippingAddress?> fetchDefaultAddress() async {
    final json = await _client.getJson('/shipping/default');
    if (json.isEmpty) return null;
    return ShippingAddress(
      id: json['id']! as String,
      recipient: json['recipient']! as String,
      line1: json['line1']! as String,
      postalCode: json['postal_code']! as String,
    );
  }

  Future<void> putAddress(ShippingAddress address) {
    return _client.postJson('/shipping/default', {
      'id': address.id,
      'recipient': address.recipient,
      'line1': address.line1,
      'postal_code': address.postalCode,
    });
  }
}
