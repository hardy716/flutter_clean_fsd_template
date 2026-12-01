import 'package:hooks_riverpod/experimental/mutation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/experimental/scope.dart';

import '../../../features/order/order.dart';
import 'order_submission.dart';

/// Draws the submit control and reports what the operation is doing.
///
/// It combines two independent features' states to decide *enabled*, which is
/// page work. The operation itself belongs to `features/order/` and arrives
/// through that feature's barrel.
///
/// Declares `submitOrderAction`, not `currentOrderId`: this widget never reads
/// `currentOrderIdProvider` directly, only `submitOrderActionProvider` (itself
/// scoped on `currentOrderId`) inside the submit callback.
@Dependencies([submitOrderAction])
class OrderSubmitButton extends ConsumerWidget {
  const OrderSubmitButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSubmit = ref.watch(canSubmitOrderProvider);
    final submission = ref.watch(submitOrderMutation);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (submission case MutationError(:final error))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '$error',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          if (submission is MutationSuccess)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Order placed'),
            ),
          ElevatedButton(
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
        ],
      ),
    );
  }
}
