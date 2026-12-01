import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/counter_status.dart';

part 'counter_status_notifier.g.dart';

/// Holds the session status. The router redirects off it, the start button
/// renders off it, and `CounterSessionNotifier` is what moves it.
///
/// `keepAlive` for two reasons, and the second one is not optional. Session
/// status is app-scoped: the router subscribes for the whole run, so there is
/// no point at which dropping it would be correct. And `CounterSessionNotifier`
/// is itself `keepAlive`, so `riverpod_lint`'s
/// `only_use_keep_alive_inside_keep_alive` rejects an autoDispose status here —
/// a diagnostic that cannot be silenced with `// ignore:`, because it is an
/// `analysis_server_plugin` warning rather than a core-analyzer lint.
@Riverpod(keepAlive: true)
class CounterStatusNotifier extends _$CounterStatusNotifier {
  @override
  CounterStatus build() => const CounterStatus.stopped();

  void markStopped() => state = const CounterStatus.stopped();
  void markStarting() => state = const CounterStatus.starting();
  void markStarted() => state = const CounterStatus.started();
  void markError(String message) => state = CounterStatus.error(message);
}
