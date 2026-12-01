import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'app/app.dart';
import 'app/observers/logging_observer.dart';

void main() {
  runApp(ProviderScope(observers: [LoggingObserver()], child: const App()));
}
