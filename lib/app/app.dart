import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';

/// Holds the `GoRouter` for the app's lifetime and disposes it with the widget.
///
/// A `HookWidget` rather than a `StatefulWidget` because `useMemoized` plus
/// `useEffect` says "create this once, tear it down on unmount" in four lines,
/// with the creation and the teardown next to each other instead of in two
/// different methods.
///
/// A `StatefulWidget` would be equally correct. This standard does not forbid
/// one and does not treat it as a smell — an earlier version of this comment
/// justified the choice by citing a private team document, which is no
/// justification at all to anyone reading this repository. What actually
/// matters is the separation this widget demonstrates: it holds a router and
/// no business state whatsoever. Mixing UI lifecycle with business state is
/// the thing to avoid, not a particular base class.
class App extends HookWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = useMemoized(buildRouter);

    // A GoRouter owns listeners and a route-information provider. Creating one
    // without disposing it leaks them on every hot restart and on any rebuild
    // that remounts this widget.
    useEffect(() => router.dispose, [router]);

    return MaterialApp.router(title: 'Clean FSD', routerConfig: router);
  }
}
