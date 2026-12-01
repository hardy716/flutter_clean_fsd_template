# Clean FSD for Flutter

A starting point for new Flutter projects: feature-first structure, Riverpod code generation, and a
dependency rule that fails the build instead of waiting for a reviewer to notice.

Copy it, rename the package, start building. A fresh clone analyzes clean and passes its tests with
no code-generation step.

> **Arriving from Feature-Sliced Design?** Clean FSD is a derivative, not canonical FSD — it folds
> six layers into four and replaces segments with `data`/`domain`/`presentation`. If you want the
> canonical structure, the template for it is
> **[hardy716/fsd_flutter_template](https://github.com/hardy716/fsd_flutter_template)**, and
> [`example/counter/`](example/counter/README.md) here is a canonical-FSD app rebuilt on these
> layers so the two can be read side by side.

| | |
|---|---|
| Flutter / Dart | 3.50.1 stable / 3.14.0 |
| State + DI | Riverpod 3.5.0, `@riverpod` code generation |
| Routing | `go_router` 18.1.5, name-based |
| Material | `material_ui` 1.12.0 — `package:flutter/material.dart` is deprecated after Flutter 3.47 |
| Source | 36 files under `lib/` — 26 hand-written, 10 committed generated |
| Tests | 28 across 8 files, including 9 architecture assertions |
| Reference slice | one order screen: `shipping` + `payment` features, `order` coordinating them |
| Example app | [`example/counter/`](example/counter/README.md) — a canonical-FSD app on these layers |
| Licence | MIT |

Architecture designed by hardys.

---

## The idea

Layer-first Clean Architecture puts `data/`, `domain/` and `presentation/` at the top of the tree,
so one feature's change lands in three directories far apart. Feature-Sliced Design fixes that by
slicing vertically, and pays for it with six layers.

Clean FSD keeps FSD's vertical slice and Clean Architecture's inward direction, and spends the depth
it saves on a **stateless assembly layer** and a **dependency rule a machine checks**.

```
  app/       router · observers · composition root     may import everything below
    │
  pages/     one route each: layout and affordances    feature barrels only
    │
  features/  one capability each, end to end           shared/ + other barrels, acyclic
    │        data/ · domain/ · presentation/
    │
  shared/    network · route names · session · ui      imports nothing above it
```

Each feature publishes exactly one file. Everything below it is private, and a test enforces that —
including the part that is easy to get wrong: `export … show someNotifierProvider` does **not** make
a provider read-only, because `show` filters names rather than capabilities.

```dart
// features/shipping/shipping.dart — the only file outsiders may import
export 'domain/entities/shipping_address.dart';
export 'presentation/notifiers/shipping_notifier.dart'
    show shippingAddressProvider,      // a read-only value
         isShippingValidProvider,      // a read-only projection
         saveShippingAddressMutation;  // an intent-named action
export 'presentation/widgets/shipping_address_section.dart';
// shippingNotifierProvider is withheld. A barrel that exported it would fail the suite.
```

## Getting started

```bash
git clone https://github.com/hardy716/flutter_clean_fsd_template.git my_app
cd my_app
flutter pub get
flutter test            # expect "+28: All tests passed!"
flutter run
```

Then rename the package. Three edits are required:

```
pubspec.yaml:1                                 name: flutter_clean_fsd_template
test/architecture/dependency_rule_test.dart    const _package = 'flutter_clean_fsd_template';
                                               ← miss this one and the rules go blind to
                                                 package: imports while staying green
test/**                                        29 package: imports across 7 files:
                                               grep -rl 'package:flutter_clean_fsd_template/' test
```

`lib/` uses relative imports, so it has zero hits. Before you ship, do a platform pass — bundle
ids, labels, and the Android source directory:

```bash
grep -rniE 'flutter[-_ ]?clean[-_ ]?fsd[-_ ]?template' . --exclude-dir=.git
grep -rn 'Clean FSD' lib android ios      # the brand text, chosen separately from the package name
```

Only `android/` and `ios/` are committed; run `flutter create --platforms=…` for any others.

When you no longer need the example, delete `lib/features/`, `lib/pages/`, `test/features/` and
`test/pages/`. Keep `lib/app/`, `lib/shared/`, `test/architecture/`, `analysis_options.yaml` and
`build.yaml`.

## Commands

| Command | What it protects |
|---|---|
| `flutter analyze` | `riverpod_lint` runs here as an analyzer plugin; one run covers `example/counter` too |
| `flutter test` | includes the architecture assertions — no separate wiring |
| `dart format --output=none --set-exit-if-changed .` | CI fails on a formatting difference |
| `dart run build_runner build && git diff --exit-code` | the only check that catches a stale committed `*.g.dart` |

All of them run in CI on every push and pull request. `flutter test` does not reach a nested
package, so `example/counter` needs its own run.

## Documentation

| | |
|---|---|
| **[AGENTS.md](AGENTS.md)** | the rules and the verification commands — start here if you are about to change something |
| **[docs/architecture.md](docs/architecture.md)** | the standard: layers, the dependency rule, the five principles, one tap end to end |
| **[docs/conventions.md](docs/conventions.md)** | commands, codegen policy, `AsyncValue`, `keepAlive`, testing |
| **[docs/decisions/](docs/decisions/)** | why each contested choice was made, and what it costs |

The decision records are where the arguments live, including the ones against this design:

- [001 — toolchain pins](docs/decisions/001-toolchain-pins.md) · four version traps, measured
- [002 — no UseCase layer](docs/decisions/002-no-usecase-layer.md) · and what dropping repository interfaces gives up
- [003 — four layers](docs/decisions/003-four-layers.md) · why `entities/` and `widgets/` are gone, and when to add one back
- [004 — architecture test scope](docs/decisions/004-architecture-test-scope.md) · the nine assertions, the five things they miss, and how to prove they bite
- [005 — scoped route parameters](docs/decisions/005-scoped-route-params.md) · and when a family provider is the better answer
- [006 — mutations for writes](docs/decisions/006-mutations-for-writes.md) · standardising on an experimental API, and containing it
- [007 — page versus coordinating feature](docs/decisions/007-page-vs-feature.md) · where cross-feature logic belongs

## Scope

This is a standard for **new** projects. Retrofitting an application that is already consistent
with a different, coherent structure buys churn rather than correctness. Adopt it on the next
greenfield project — or adopt one piece: the architecture test stands alone and is about 300 lines
with no dependencies beyond `path`.
