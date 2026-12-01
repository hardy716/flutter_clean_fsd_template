import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../counter/counter.dart';
import 'counter_status_notifier.dart';

part 'counter_session_notifier.g.dart';

/// Opens and closes a counter session.
///
/// This is the one feature-to-feature edge in the app: it imports
/// `features/counter/counter.dart` — the **barrel**, never a path inside it —
/// because warming the counter is part of starting a session. One
/// unidirectional edge is legal under the dependency rule; the edge back from
/// `counter` to here does not exist, so the feature graph stays acyclic and
/// the architecture test passes.
///
/// `keepAlive` because [start] outlives the widget that triggers it: the
/// button is gone from the tree (status becomes `started`, which renders
/// nothing) long before the awaits finish, and an autoDispose notifier would
/// be collected mid-flight.
@Riverpod(keepAlive: true)
class CounterSessionNotifier extends _$CounterSessionNotifier {
  @override
  void build() {}

  Future<void> start() async {
    final status = ref.read(counterStatusNotifierProvider.notifier);
    status.markStarting();

    try {
      await _initialize();
      await ref.read(counterRepositoryProvider).fetch();
      await _loadSettings();
      status.markStarted();
    } on Exception catch (error) {
      status.markError(error.toString());
    }
  }

  void stop() => ref.read(counterStatusNotifierProvider.notifier).markStopped();

  // Placeholders for the real startup work, keeping its latency.
  Future<void> _initialize() =>
      Future<void>.delayed(const Duration(milliseconds: 800));

  Future<void> _loadSettings() =>
      Future<void>.delayed(const Duration(milliseconds: 200));
}
