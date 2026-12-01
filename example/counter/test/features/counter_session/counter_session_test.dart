import 'package:clean_fsd_counter/features/counter_session/counter_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'start walks stopped -> starting -> started, stop returns to stopped',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(counterStatusNotifierProvider, (_, _) {});

      expect(
        container.read(counterStatusNotifierProvider),
        isA<CounterStopped>(),
      );

      final session = container.read(counterSessionNotifierProvider.notifier);
      final pending = session.start();

      expect(
        container.read(counterStatusNotifierProvider),
        isA<CounterStarting>(),
      );

      await pending;
      expect(
        container.read(counterStatusNotifierProvider),
        isA<CounterStarted>(),
      );

      session.stop();
      expect(
        container.read(counterStatusNotifierProvider),
        isA<CounterStopped>(),
      );
    },
  );

  test('the session survives losing every listener mid-start', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // No listener is ever registered on the session itself — the start button
    // is gone from the tree long before these awaits finish. keepAlive is what
    // makes this safe.
    final pending = container
        .read(counterSessionNotifierProvider.notifier)
        .start();
    await pending;

    expect(
      container.read(counterStatusNotifierProvider),
      isA<CounterStarted>(),
    );
  });
}
