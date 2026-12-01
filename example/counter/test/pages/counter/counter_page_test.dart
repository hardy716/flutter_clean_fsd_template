import 'package:clean_fsd_counter/pages/counter/counter_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap() => const ProviderScope(child: MaterialApp(home: CounterPage()));

/// Settles the first load (500 ms in the repository).
Future<void> _load(WidgetTester tester) async {
  await tester.pumpWidget(_wrap());
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('captions the first load Initializing..., then shows the value', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    expect(find.text('Initializing...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Initializing...'), findsNothing);
    expect(find.text('Counter is...'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Zero'), findsOneWidget);
  });

  testWidgets('shows the app bar title, info action and back control', (
    tester,
  ) async {
    await _load(tester);

    expect(find.text('Counter'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
  });

  testWidgets('increment raises the value and captions the last action', (
    tester,
  ) async {
    await _load(tester);

    await tester.tap(find.text('Increment'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('1'), findsOneWidget);
    expect(find.text('Positive! 😊'), findsOneWidget);
    expect(find.textContaining('Last action: increment'), findsOneWidget);
  });

  testWidgets('decrement past zero captions the negative verdict', (
    tester,
  ) async {
    await _load(tester);

    await tester.tap(find.text('Decrement'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('-1'), findsOneWidget);
    expect(find.text('Negative 🤔'), findsOneWidget);
  });

  testWidgets('a mutation in flight captions Processing... and disables all '
      'three buttons', (tester) async {
    await _load(tester);

    await tester.tap(find.text('Increment'));
    await tester.pump();

    expect(find.text('Processing...'), findsOneWidget);
    for (final label in ['Increment', 'Decrement', 'Reset']) {
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(button.onPressed, isNull, reason: '$label must be disabled');
    }

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Processing...'), findsNothing);
  });

  testWidgets('reset asks for confirmation and cancelling changes nothing', (
    tester,
  ) async {
    await _load(tester);
    await tester.tap(find.text('Increment'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Counter'), findsOneWidget);
    expect(find.text('Are you sure you want to reset?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Counter'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('confirming the reset returns the value to zero', (tester) async {
    await _load(tester);
    await tester.tap(find.text('Increment'));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    // The dialog's confirm button carries the same label as the trigger.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Reset'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('0'), findsOneWidget);
    expect(find.text('Zero'), findsOneWidget);
    expect(find.textContaining('Last action: reset'), findsOneWidget);
  });

  testWidgets('the info dialog lists the packages', (tester) async {
    await _load(tester);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Information'), findsOneWidget);
    expect(find.textContaining('Riverpod: State Management'), findsOneWidget);
    expect(find.textContaining('Dio: HTTP Client'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Information'), findsNothing);
  });
}
