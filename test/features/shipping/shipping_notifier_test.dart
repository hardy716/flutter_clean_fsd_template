import 'package:flutter_clean_fsd_template/features/shipping/data/shipping_repository.dart';
import 'package:flutter_clean_fsd_template/features/shipping/presentation/notifiers/shipping_notifier.dart';
import 'package:flutter_clean_fsd_template/features/shipping/data/shipping_remote_data_source.dart';
import 'package:flutter_clean_fsd_template/features/shipping/shipping.dart';
import 'package:flutter_clean_fsd_template/shared/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class _FakeRepository implements ShippingRepository {
  _FakeRepository(this._address, {this.shouldThrow = false});

  final ShippingAddress? _address;
  final bool shouldThrow;
  final List<ShippingAddress> saved = [];

  @override
  Future<ShippingAddress?> defaultAddress() async {
    if (shouldThrow) throw Exception('boom');
    return _address;
  }

  @override
  Future<void> save(ShippingAddress address) async {
    if (shouldThrow) throw Exception('boom');
    saved.add(address);
  }
}

const _address = ShippingAddress(
  id: 'a1',
  recipient: 'Hardy',
  line1: '1 Example St',
  postalCode: '00000',
);

ProviderContainer _container(ShippingRepository repo) {
  final container = ProviderContainer(
    overrides: [shippingRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('isShippingValid is false while loading', () {
    final container = _container(_FakeRepository(_address));
    expect(container.read(isShippingValidProvider), isFalse);
  });

  test('isShippingValid is true once a non-null address loads', () async {
    final container = _container(_FakeRepository(_address));
    await container.read(shippingNotifierProvider.future);
    expect(container.read(isShippingValidProvider), isTrue);
  });

  test('isShippingValid is false when the address loads as null', () async {
    final container = _container(_FakeRepository(null));
    await container.read(shippingNotifierProvider.future);
    // The distinction this test exists for: loaded-null must be
    // distinguishable from still-loading. hasValue is true here.
    expect(container.read(shippingNotifierProvider).hasValue, isTrue);
    expect(container.read(isShippingValidProvider), isFalse);
  });

  test('ApiException never escapes data/: the repository maps it', () async {
    // The error-mapping boundary, driven through the real transport rather
    // than a fake repository: an empty client 404s, and what comes back out
    // of data/ must be the domain failure.
    final repository = ShippingRepository(
      ShippingRemoteDataSource(ApiClient.empty()),
    );

    await expectLater(
      repository.defaultAddress(),
      throwsA(isA<ShippingFailure>()),
    );
  });

  test('isShippingValid is false on error', () async {
    final container = _container(_FakeRepository(null, shouldThrow: true));
    await expectLater(
      container.read(shippingNotifierProvider.future),
      throwsA(anything),
    );
    expect(container.read(isShippingValidProvider), isFalse);
  });
}
