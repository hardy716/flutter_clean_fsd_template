import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/counter_repository.dart';
import '../../domain/entities/counter.dart';
import '../../domain/entities/counter_action.dart';
import '../../domain/entities/counter_state.dart';

part 'counter_notifier.g.dart';

/// Owns the counter screen's state and the three mutations that change it.
///
/// Reads and writes live together here on purpose. Canonical FSD split them —
/// the value in an `entities/counter` slice, the mutations in a
/// `features/counter-actions` slice — because an entity layer is read-only by
/// definition. Clean FSD has no entity layer, so a slice owns its whole
/// lifecycle and the split has nothing left to express.
///
/// autoDispose, deliberately: leaving the screen drops the state and returning
/// re-fetches, exactly as the canonical-FSD original behaves. The count itself
/// survives in [CounterRepository], which is `keepAlive`.
@riverpod
class CounterNotifier extends _$CounterNotifier {
  @override
  CounterState build() {
    // Deferred to a microtask: build() has to return before the notifier is
    // allowed to assign `state`.
    unawaited(Future.microtask(_load));
    return const CounterState.initial();
  }

  Future<void> increment() => _apply(CounterAction.increment);
  Future<void> decrement() => _apply(CounterAction.decrement);
  Future<void> reset() => _apply(CounterAction.reset);

  /// First load. Stays on [CounterInitial] while it runs, so the screen reads
  /// "Initializing..." rather than the "Processing..." a mutation shows.
  Future<void> _load() => _settle(
    (repository) => repository.fetch(),
    markLoading: false,
  );

  Future<void> _apply(CounterAction action) => _settle(
    (repository) => repository.apply(action),
    markLoading: true,
  );

  Future<void> _settle(
    Future<Counter> Function(CounterRepository repository) request, {
    required bool markLoading,
  }) async {
    final repository = ref.read(counterRepositoryProvider);
    if (markLoading) state = const CounterState.loading();

    try {
      final counter = await request(repository);
      if (ref.mounted) state = CounterState.loaded(counter);
    } on Exception catch (error) {
      if (ref.mounted) state = CounterState.error(error.toString());
    }
  }
}
