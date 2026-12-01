import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/ui/app_button.dart';
import '../../domain/entities/counter_state.dart';
import '../notifiers/counter_notifier.dart';

class ResetButton extends ConsumerWidget {
  const ResetButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(counterNotifierProvider).isLoading;

    return AppButton.icon(
      onPressed: isLoading ? null : () => _confirm(context, ref),
      icon: Icons.refresh,
      label: 'Reset',
      variant: AppButtonVariant.text,
    );
  }

  void _confirm(BuildContext context, WidgetRef ref) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reset Counter'),
          content: const Text('Are you sure you want to reset?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                unawaited(ref.read(counterNotifierProvider.notifier).reset());
              },
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}
