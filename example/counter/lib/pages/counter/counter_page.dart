import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/counter/counter.dart';
import '../../features/counter_session/counter_session.dart';
import '../../shared/ui/configurable_app_bar.dart';
import 'widgets/counter_controls.dart';

/// Assembles the counter screen out of two slices.
///
/// The display and the controls come from `features/counter/`; closing the
/// session comes from `features/counter_session/`. Both arrive through their
/// barrels, and the page itself holds no state — which is the whole job of a
/// page in this layout.
class CounterPage extends ConsumerWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: ConfigurableAppBar(
        config: AppBarConfig(
          title: 'Counter',
          actions: [
            AppBarAction(
              icon: Icons.info_outline,
              onPressed: () => _showInfoDialog(context),
              tooltip: 'Information',
            ),
          ],
        ),
        onLeadingPressed: () =>
            ref.read(counterSessionNotifierProvider.notifier).stop(),
      ),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(flex: 2, child: CounterDisplay()),
            Expanded(child: CounterControls()),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Information'),
          content: const Text(
            'This counter uses the following packages:\n\n'
            '• Riverpod: State Management\n'
            '• Go Router: Routing\n'
            '• Freezed: Immutable Objects\n'
            '• Dio: HTTP Client',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }
}
