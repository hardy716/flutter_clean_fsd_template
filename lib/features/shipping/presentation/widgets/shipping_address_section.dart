import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../notifiers/shipping_notifier.dart';

/// Self-contained shipping block: owns its own loading, error and save UI.
/// Drop it into any page without the page knowing anything about shipping.
class ShippingAddressSection extends ConsumerWidget {
  const ShippingAddressSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(shippingNotifierProvider);
    final save = ref.watch(saveShippingAddressMutation);

    return switch (address) {
      AsyncValue(hasError: true, :final error) => ListTile(
        title: const Text('Shipping'),
        subtitle: Text('$error'),
      ),
      AsyncValue(hasValue: true, :final value) => ListTile(
        title: const Text('Shipping'),
        subtitle: Text(value?.line1 ?? 'No default address'),
        trailing: save is MutationPending
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
      ),
      _ => const ListTile(title: Text('Shipping'), subtitle: Text('Loading…')),
    };
  }
}
