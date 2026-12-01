import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import 'order_submission.dart';

/// Combines two independent features' states. Lives under the page, because
/// the composition belongs to the page, not to either feature.
///
/// Declares `submitOrderAction`, not `currentOrderId`: this widget never
/// reads `currentOrderIdProvider` directly, only `submitOrderActionProvider`
/// (itself scoped on `currentOrderId`) inside the submit callback.
@Dependencies([submitOrderAction])
class OrderSubmitButton extends ConsumerWidget {
  const OrderSubmitButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSubmit = ref.watch(canSubmitOrderProvider);
    final submission = ref.watch(submitOrderMutation);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: canSubmit && submission is! MutationPending
            ? () {
                submitOrderMutation.run(ref, (tsx) async {
                  await tsx.get(submitOrderActionProvider)();
                });
              }
            : null,
        child: submission is MutationPending
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Place order'),
      ),
    );
  }
}
