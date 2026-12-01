import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/network/api_client.dart';
import '../domain/entities/shipping_address.dart';
import 'shipping_remote_data_source.dart';

part 'shipping_repository.g.dart';

/// Thrown for shipping failures the domain can act on.
class ShippingFailure implements Exception {
  const ShippingFailure(this.message);
  final String message;

  @override
  String toString() => 'ShippingFailure: $message';
}

/// Single concrete repository. There is deliberately **no** abstract
/// `ShippingRepository` interface: tests substitute behavior with
/// `ProviderScope(overrides: [shippingRepositoryProvider.overrideWithValue(...)])`,
/// which makes a one-implementation interface the same dead formalism that
/// principle (5) removes from pass-through UseCases.
///
/// This is also the error-mapping boundary: [ApiException] is caught here and
/// never escapes `data/`.
class ShippingRepository {
  const ShippingRepository(this._remote);

  final ShippingRemoteDataSource _remote;

  Future<ShippingAddress?> defaultAddress() async {
    try {
      return await _remote.fetchDefaultAddress();
    } on ApiException catch (e) {
      throw ShippingFailure('Could not load the default address: ${e.message}');
    }
  }

  Future<void> save(ShippingAddress address) async {
    try {
      await _remote.putAddress(address);
    } on ApiException catch (e) {
      throw ShippingFailure('Could not save the address: ${e.message}');
    }
  }
}

@riverpod
ShippingRepository shippingRepository(Ref ref) =>
    ShippingRepository(ShippingRemoteDataSource(ref.watch(apiClientProvider)));
