import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/counter_session/counter_session.dart';
import '../pages/counter/counter_page.dart';
import '../pages/home/home_page.dart';
import '../shared/routing/app_routes.dart';

part 'router.g.dart';

/// Binds route names from [AppRoutes] to page widgets, and keeps the location
/// in step with the session status.
///
/// This is the only file that knows both a route name and a page widget. It
/// reads `counter_session` through that slice's barrel, which is an `app/` to
/// `features/` dependency — allowed, and the reverse never happens.
@riverpod
GoRouter appRouter(Ref ref) {
  // GoRouter wants a Listenable, Riverpod speaks providers. This bridges them.
  final refresh = ValueNotifier<int>(0);
  ref.listen(counterStatusNotifierProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.homePath,
    refreshListenable: refresh,
    redirect: (context, state) {
      final started =
          ref.read(counterStatusNotifierProvider) is CounterStarted;
      final goingToCounter = state.matchedLocation == AppRoutes.counterPath;

      if (!started && goingToCounter) return AppRoutes.homePath;
      if (started && !goingToCounter) return AppRoutes.counterPath;
      return null;
    },
    routes: [
      GoRoute(
        name: AppRoutes.home,
        path: AppRoutes.homePath,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        name: AppRoutes.counter,
        path: AppRoutes.counterPath,
        builder: (context, state) => const CounterPage(),
      ),
    ],
  );
}
