import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/ui/app_button.dart';
import '../../domain/entities/counter_status.dart';
import '../notifiers/counter_session_notifier.dart';
import '../notifiers/counter_status_notifier.dart';

/// The home screen's session control. Renders nothing once the session is
/// running, because the router has already left for the counter screen.
class StartButton extends ConsumerWidget {
  const StartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(counterStatusNotifierProvider);
    final session = ref.read(counterSessionNotifierProvider.notifier);

    return switch (status) {
      CounterStopped() => AppButton.icon(
        onPressed: () => unawaited(session.start()),
        icon: Icons.play_arrow,
        label: 'Start Counter',
      ),
      CounterStarting() => const AppButton(
        onPressed: null,
        icon: Icons.hourglass_empty,
        child: Text('Starting...'),
      ),
      CounterStarted() => const SizedBox.shrink(),
      CounterStatusError() => AppButton.icon(
        onPressed: () => unawaited(session.start()),
        icon: Icons.refresh,
        label: 'Retry',
      ),
    };
  }
}
