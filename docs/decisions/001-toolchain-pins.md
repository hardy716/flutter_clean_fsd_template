# 001 — The toolchain is pinned exactly, and the pins are not preference

| Package | Version | |
|---|---|---|
| Flutter | 3.50.1 stable | |
| Dart | 3.14.0 | |
| `riverpod` | 3.5.0 | pinned **by** `riverpod_annotation`, not by us |
| `riverpod_annotation` | 4.0.8 | |
| `riverpod_generator` | 4.0.10 | |
| `hooks_riverpod` | 3.5.0 | |
| `flutter_hooks` | 0.21.4 | |
| `go_router` | 18.1.5 | |
| `build_runner` | 2.17.1 | |
| `material_ui` | `^1.12.0` | the one caret — see trap 4 |
| `riverpod_lint` | 3.2.0 | **analyzer plugin, not a dependency** |

These are the versions `pub` resolved from intent-shaped ranges, then pinned exactly from
`pubspec.lock`. They were not hand-picked: hand-solving a Riverpod + `analyzer` + `build_runner`
graph does not work. Every one of them is, as of this writing, the latest published version — not
as a goal, but as a consequence of trap 2.

---

## Trap 1 — `riverpod_annotation` pins `riverpod` with no caret

Its own pubspec says `riverpod: 3.5.0`, exactly. **Adopting codegen locks the core version to
whatever `riverpod_annotation` pins.** A Riverpod upgrade is therefore a deliberate task — bump
`riverpod_annotation`, re-resolve, re-pin — never a side effect of `pub upgrade`.

This is standing policy rather than a one-release accident: `riverpod_annotation` 4.0.2 pinned
`riverpod: 3.2.1` the same way.

## Trap 2 — the floors move under you, and the floor is what moves the SDK

It is tempting to read the installed SDK as a *ceiling* over the stack. True at any one instant,
and the wrong thing to plan around. What happens over time is that packages raise their **floors**:

```
  riverpod             3.5.0   Dart ^3.12.0
  riverpod_annotation  4.0.8   Dart ^3.12.0
  riverpod_generator   4.0.10  Dart ^3.12.0
  hooks_riverpod       3.5.0   Dart ^3.12.0    Flutter >=3.0.0
  riverpod_lint        3.2.0   Dart >=3.13.0   ← highest Dart floor in the set
  go_router           18.1.5   Dart ^3.12.0    Flutter >=3.44.0
  flutter_hooks        0.21.4                  Flutter >=3.47.0  ← highest Flutter floor
```

Those floors are why this project left Flutter 3.41.8. It did not choose to: **on 3.50.1 the old
pins had no solution at all.** `riverpod_generator` 4.0.3 requires `analyzer ^9.0.0`, while the
3.50.1 `flutter_test` forces `test_api` 0.7.14 and `matcher` 0.12.20. `pub` fails outright — there
is no degraded mode to sit in and no subset of the old pins that still resolves.

So the order is fixed: **move the Flutter SDK, then re-resolve, then re-pin from the new lock.**
Never hand-edit a version in `pubspec.yaml` to chase a solver error.

## Trap 3 — `riverpod_lint` resolves in a different universe

It is declared in `analysis_options.yaml`'s top-level `plugins:` key, built on
`analysis_server_plugin` — **not** `custom_lint`, which appears nowhere in this project.

```
  pubspec.yaml                        analysis_options.yaml
    dependencies:                       plugins:
      riverpod            3.5.0           riverpod_lint: 3.2.0
      riverpod_annotation 4.0.8                │
      build_runner        2.17.1               │  resolved SEPARATELY, by the
         │                                     │  analyzer plugin host, in
         │  resolved by `flutter pub get`      ▼  ~/.dartServer/.plugin_manager/
         ▼                                its own private pubspec + lock
    pubspec.lock                             analyzer        14.7.0
      analyzer  14.7.0                       analyzer_plugin  0.14.20
      riverpod  3.5.0                        riverpod         3.5.0
      (analyzer is transitive,               riverpod_lint    3.2.0
       via build_runner)
```

Today the two sides agree. **That agreement is a coincidence, not a guarantee**, and it has not
always held: under the previous pins the same two columns read `analyzer` 9.0.0 against 12.1.0 and
`riverpod` 3.2.1 against 3.3.2, read directly out of that private lock file.

Two consequences:

- **Pin `riverpod_lint` exactly, not with a caret.** This migration demonstrated the hazard rather
  than predicting it: under Dart 3.11.5 a floating `^3.1.3` was capped at 3.1.4, and on Dart 3.14.0
  the *identical* constraint resolves to 3.2.0 — a two-minor jump that pulls a newer `riverpod`
  onto the plugin side, with no change to any file in the repository. The exact pin makes that jump
  a decision. (3.1.4 → 3.2.0 here was one, and it added a rule: `prefer_keep_alive_annotation`.)
- **Never write a two-bound range** such as `">=3.1.3 <3.1.6"` in the `plugins:` block. The plugin
  host re-serializes whatever is written there into its synthetic `pubspec.yaml` **unquoted**, and
  a constraint containing a space breaks that file's YAML parse
  (`Error on line 9, column 19: Expected comment or line break`). A bare caret or a bare exact
  version has no space and round-trips safely. This is an upstream defect in the plugin host.

## Trap 4 — Material moved out of the SDK, and its replacement must float

Flutter 3.47 deprecated `package:flutter/material.dart` in favour of
`package:material_ui/material_ui.dart`. On 3.50.1 every Material import raises a
`deprecated_member_use` info, and that is enough to make `flutter analyze` exit non-zero — which
would break the promise that a fresh clone analyzes clean. `flutter create` on 3.50.1 already emits
the new import and declares the dependency, so this project follows it rather than suppressing the
diagnostic.

`material_ui` is the **one** dependency here that keeps a caret. It ships in lockstep with the
Flutter SDK — `flutter create` itself writes `^1.1.0` — so an exact pin would collide the next time
the SDK moves. The exact pins exist for the codegen graph, whose members constrain each other; a UI
package that tracks the SDK is a different problem and takes a different answer.

`package:flutter/foundation.dart` is **not** deprecated.

---

## Not pinned, and arguably should be

The Flutter SDK version itself is pinned in CI and written down here, but there is no
[FVM](https://fvm.app) configuration, so a contributor's local SDK can differ from the one CI
verifies against. For a template that documents exact pins, that is an inconsistency worth closing.
