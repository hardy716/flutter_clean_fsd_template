import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/shipping_repository.dart';
import '../../domain/entities/shipping_address.dart';

part 'shipping_notifier.g.dart';

/// Writes go through a [Mutation], not through the notifier's own state.
///
/// Setting `state = AsyncLoading()` would discard the address currently on
/// screen and flicker. The public API that used to paper over that
/// (`AsyncValue.copyWithPrevious`) is `@internal` as of riverpod 3.0
/// (riverpod 3.5.0 `CHANGELOG.md:201`). Mutations exist for exactly this:
/// "Preserve the state of providers while the operation is running."
/// (riverpod 3.5.0 `lib/src/core/mutations.dart:197`)
final saveShippingAddressMutation = Mutation<void>(
  label: 'saveShippingAddress',
);

@riverpod
class ShippingNotifier extends _$ShippingNotifier {
  @override
  Future<ShippingAddress?> build() {
    return ref.watch(shippingRepositoryProvider).defaultAddress();
  }

  /// Persists [address] and refreshes this provider.
  ///
  /// Call it from the UI through [saveShippingAddressMutation] so the pending
  /// and error states are observable without clearing the current address.
  Future<void> saveAddress(ShippingAddress address) async {
    await ref.read(shippingRepositoryProvider).save(address);
    ref.invalidateSelf();
    await future;
  }
}

/// The saved address, or null when there is nothing usable yet.
///
/// This is the read-only value other layers get. The notifier itself stays
/// private, so nobody outside the feature can write through it.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod 3.5.0 `lib/src/core/async_value.dart:117`, against the `value`
/// getter documented at `:551`). An error state has no data record, so this is
/// null on error too.
@riverpod
ShippingAddress? shippingAddress(Ref ref) {
  final state = ref.watch(shippingNotifierProvider);
  return state.hasValue ? state.value : null;
}

/// Whether the order may proceed on shipping grounds.
@riverpod
bool isShippingValid(Ref ref) => ref.watch(shippingAddressProvider) != null;
