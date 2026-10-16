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
/// (riverpod-3.2.1/CHANGELOG.md:85). Mutations exist for exactly this:
/// "Preserve the state of providers while the operation is running. Allow the
/// UI to react to the state of the operation."
/// (riverpod-3.2.1/lib/src/core/mutations.dart:203)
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

/// Read-only projection for other layers.
///
/// `hasValue` — not `value != null` — is the "loaded" test, because the value
/// type is nullable: `AsyncValue.value` returns null both for loaded-null and
/// for not-loaded, while `hasValue` reflects whether a data record exists at
/// all (riverpod-3.2.1/lib/src/core/async_value.dart:117 vs :551). An error
/// state has no data record, so this is false on error too.
@riverpod
bool isShippingValid(Ref ref) {
  final state = ref.watch(shippingNotifierProvider);
  return state.hasValue && state.value != null;
}
