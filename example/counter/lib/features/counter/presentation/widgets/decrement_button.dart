import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/ui/app_button.dart';
import '../../domain/entities/counter_state.dart';
import '../notifiers/counter_notifier.dart';

class DecrementButton extends ConsumerWidget {
  const DecrementButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(counterNotifierProvider).isLoading;

    return AppButton.icon(
      onPressed: isLoading
          ? null
          : () => ref.read(counterNotifierProvider.notifier).decrement(),
      icon: Icons.remove,
      label: 'Decrement',
      variant: AppButtonVariant.outlined,
    );
  }
}
