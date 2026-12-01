import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../features/counter_session/counter_session.dart';
import '../../shared/ui/app_button.dart';
import '../../shared/ui/configurable_app_bar.dart';
import 'widgets/home_welcome_section.dart';

/// Assembles the landing screen. Holds no state and owns no logic: the session
/// control is the `counter_session` slice's widget, reached through its barrel.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ConfigurableAppBar(
        config: AppBarConfig(title: 'FSD Counter App', showLeading: false),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              const HomeWelcomeSection(
                welcomeMessage:
                    'Welcome to the Counter App with FSD architecture!',
                appDescription: 'A structured Flutter app with a Feature-Sliced Design pattern.',
                icon: Icons.calculate,
              ),
              const StartButton(),
              AppButton(
                onPressed: () => _showArchitectureDialog(context),
                variant: AppButtonVariant.text,
                child: const Text('Clean FSD Architecture Information'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Describes the architecture this app is actually built on.
  ///
  /// The canonical-FSD original listed five layers here, `entities/` and
  /// `widgets/` among them. Clean FSD has four, so the text had to change:
  /// leaving it would have described a structure the reader cannot find in
  /// `lib/`. Every other string on this screen is the original's.
  void _showArchitectureDialog(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Clean FSD'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('The structure of this app:'),
                SizedBox(height: 8),
                Text('• Shared: Common components, no feature knowledge'),
                Text(
                  '• Features: One slice per capability, data/domain/presentation',
                ),
                Text('• Pages: Route composition'),
                Text('• App: Router, theme, composition root'),
                SizedBox(height: 16),
                Text(
                  'Four layers, each depending only downward. '
                  'A test fails the build when an import crosses the wrong way.',
                ),
              ],
            ),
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
