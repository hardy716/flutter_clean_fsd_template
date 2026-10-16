import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';

/// Holds the [GoRouter] instance for the app's lifetime.
///
/// `useMemoized` is the `HookWidget` equivalent of a `StatefulWidget`'s
/// `late final` field — adopted here because the team's "never
/// `StatefulWidget`" rule (`REPOS/buzz/AGENTS.md:568`) is absolute and
/// `HookWidget` matches the house idiom (`HookConsumerWidget` 70 /
/// `HookWidget` 49 / `StatefulWidget` 0 in `REPOS/buzz/mobile`). It holds no
/// business state — only the router.
class App extends HookWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = useMemoized(buildRouter);
    return MaterialApp.router(
      title: 'Feature-First Template',
      routerConfig: router,
    );
  }
}
