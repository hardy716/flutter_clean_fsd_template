import 'package:clean_fsd_counter/features/counter/counter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real repository is used rather than a fake: it holds the count in
/// memory and its delays are part of the behaviour being pinned down.
void main() {
  ProviderContainer containerWithListener() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(counterNotifierProvider, (_, _) {});
    return container;
  }

  test('opens on CounterInitial, then loads the counter', () async {
    final container = containerWithListener();

    expect(container.read(counterNotifierProvider), isA<CounterInitial>());

    await Future<void>.delayed(const Duration(milliseconds: 600));

    final state = container.read(counterNotifierProvider);
    expect(state, isA<CounterLoaded>());
    expect((state as CounterLoaded).counter.value, 0);
    expect(state.counter.lastAction, 'initialized');
    expect(state.counter.lastUpdated, isNotNull);
  });

  test(
    'increment, decrement and reset move the value and name the action',
    () async {
      final container = containerWithListener();
      await Future<void>.delayed(const Duration(milliseconds: 600));
      final notifier = container.read(counterNotifierProvider.notifier);

      Counter current() =>
          (container.read(counterNotifierProvider) as CounterLoaded).counter;

      await notifier.increment();
      expect(current().value, 1);
      expect(current().lastAction, 'increment');

      await notifier.decrement();
      await notifier.decrement();
      expect(current().value, -1);
      expect(current().lastAction, 'decrement');

      await notifier.reset();
      expect(current().value, 0);
      expect(current().lastAction, 'reset');
    },
  );

  test(
    'a mutation replaces the value with CounterLoading while it runs',
    () async {
      final container = containerWithListener();
      await Future<void>.delayed(const Duration(milliseconds: 600));

      final pending = container
          .read(counterNotifierProvider.notifier)
          .increment();

      // Deliberate: this screen clears the number and captions "Processing...".
      // That is why the write does NOT go through a riverpod Mutation, which
      // exists to keep the displayed value on screen
      // (../../docs/decisions/006-mutations-for-writes.md).
      expect(container.read(counterNotifierProvider), isA<CounterLoading>());

      await pending;
      expect(container.read(counterNotifierProvider), isA<CounterLoaded>());
    },
  );

  test(
    'the first load stays on CounterInitial, never CounterLoading',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seen = <CounterState>[];
      container.listen(counterNotifierProvider, (_, next) => seen.add(next));

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(seen.whereType<CounterLoading>(), isEmpty);
      expect(seen.last, isA<CounterLoaded>());
    },
  );

  test('displayText captions the sign', () {
    expect(const Counter(value: 0).displayText, 'Zero');
    expect(const Counter(value: 7).displayText, 'Positive! 😊');
    expect(const Counter(value: -7).displayText, 'Negative 🤔');
  });
}
