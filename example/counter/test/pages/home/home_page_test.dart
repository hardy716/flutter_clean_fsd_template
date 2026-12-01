import 'package:clean_fsd_counter/pages/home/home_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap() => const ProviderScope(child: MaterialApp(home: HomePage()));

void main() {
  testWidgets('renders the title, the welcome copy and the session control', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    expect(find.text('FSD Counter App'), findsOneWidget);
    expect(
      find.text('Welcome to the Counter App with FSD architecture!'),
      findsOneWidget,
    );
    expect(
      find.text(
        'A structured Flutter app with a Feature-Sliced Design pattern.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.calculate), findsOneWidget);
    expect(find.text('Start Counter'), findsOneWidget);
  });

  testWidgets('has no back button — it is the root route', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('the architecture dialog describes the four Clean FSD layers', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    await tester.tap(find.text('Clean FSD Architecture Information'));
    await tester.pumpAndSettle();

    expect(find.text('Clean FSD'), findsOneWidget);
    expect(find.textContaining('Shared:'), findsOneWidget);
    expect(find.textContaining('Features:'), findsOneWidget);
    expect(find.textContaining('Pages:'), findsOneWidget);
    expect(find.textContaining('App:'), findsOneWidget);
    // The layers canonical FSD has and Clean FSD folds away.
    expect(find.textContaining('Entities:'), findsNothing);
    expect(find.textContaining('Widgets:'), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Clean FSD'), findsNothing);
  });

  testWidgets('pressing start moves the button to its Starting... state', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());

    await tester.tap(find.text('Start Counter'));
    await tester.pump();

    expect(find.text('Starting...'), findsOneWidget);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);

    // Let the 800 + 500 + 200 ms start sequence finish so no timer outlives
    // the test; the button renders nothing once the session is started.
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('Starting...'), findsNothing);
    expect(find.text('Start Counter'), findsNothing);
  });
}
