import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../notifiers/payment_notifier.dart';

class PaymentMethodSection extends ConsumerWidget {
  const PaymentMethodSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final method = ref.watch(paymentNotifierProvider);

    return switch (method) {
      AsyncValue(hasError: true, :final error) => ListTile(
        title: const Text('Payment'),
        subtitle: Text('$error'),
      ),
      AsyncValue(hasValue: true, :final value) => ListTile(
        title: const Text('Payment'),
        subtitle: Text(value?.label ?? 'No payment method'),
      ),
      _ => const ListTile(title: Text('Payment'), subtitle: Text('Loading…')),
    };
  }
}
