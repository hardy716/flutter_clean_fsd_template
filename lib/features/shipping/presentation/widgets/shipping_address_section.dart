import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/shipping_address.dart';
import '../notifiers/shipping_notifier.dart';

/// Self-contained shipping block: owns its own loading, error and save UI.
/// Drop it into any page without the page knowing anything about shipping.
///
/// This is the only place in the app that may call
/// [ShippingNotifier.saveAddress], and it does so through
/// [saveShippingAddressMutation] rather than directly — which is what keeps the
/// address on screen while the write is in flight instead of flickering back to
/// a spinner.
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
        trailing: TextButton(
          onPressed: () => ref.invalidate(shippingNotifierProvider),
          child: const Text('Retry'),
        ),
      ),
      AsyncValue(hasValue: true, :final value) => ListTile(
        title: const Text('Shipping'),
        // The address stays here through a save. That is the whole reason the
        // write goes through a Mutation.
        subtitle: Text(value?.line1 ?? 'No default address'),
        trailing: switch (save) {
          MutationPending() => const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          MutationError(:final error) => IconButton(
            icon: const Icon(Icons.error_outline),
            tooltip: 'Save failed: $error',
            onPressed: value == null ? null : () => _edit(context, value),
          ),
          _ => IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit address',
            onPressed: value == null ? null : () => _edit(context, value),
          ),
        },
      ),
      _ => const ListTile(
        title: Text('Shipping'),
        subtitle: Text('Loading…'),
      ),
    };
  }

  void _edit(BuildContext context, ShippingAddress current) {
    showDialog<void>(
      context: context,
      builder: (_) => _EditAddressDialog(current: current),
    );
  }
}

class _EditAddressDialog extends HookConsumerWidget {
  const _EditAddressDialog({required this.current});

  final ShippingAddress current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController(text: current.line1);

    return AlertDialog(
      title: const Text('Edit shipping address'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Street address'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            // `tsx.get` is how a mutation reaches the notifier. The notifier
            // provider is private to this feature, which is why only a widget
            // inside the feature can run this.
            saveShippingAddressMutation.run(ref, (tsx) async {
              await tsx
                  .get(shippingNotifierProvider.notifier)
                  .saveAddress(
                    ShippingAddress(
                      id: current.id,
                      recipient: current.recipient,
                      line1: controller.text,
                      postalCode: current.postalCode,
                    ),
                  );
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
