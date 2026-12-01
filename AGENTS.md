# Working in this repository

The short version, for anyone — person or agent — making a change here. The reasoning lives in
[docs/](docs/); this file is the rules and the commands.

## Before you claim a change works

```bash
flutter analyze                                    # must print "No issues found!"
dart format --output=none --set-exit-if-changed .  # must exit 0
flutter test                                       # 28 tests, includes 9 architecture assertions
cd example/counter && flutter test                 # 27 more; the root run does not reach here
```

After editing any file with `@riverpod`, `@freezed` or `@Riverpod`:

```bash
dart run build_runner build && git diff --exit-code
```

Generated output is committed on purpose, so a non-empty diff there means the committed `*.g.dart`
was stale. Stage the regenerated files. This is the only check that catches it — `flutter analyze`
excludes `**/*.g.dart` by design.

All of the above runs in CI on every push and pull request.

## Where code goes

```
lib/app/        router, observers, composition root      — may import everything below
lib/pages/      one route each: layout, affordances       — feature barrels only
lib/features/   one capability each, end to end           — shared/ + other barrels, acyclic
lib/shared/     network, route names, session, ui         — imports nothing above it
```

Inside a feature: `data/` and `presentation/` may both see `domain/`; `domain/` sees neither.

| You are adding | Put it in |
|---|---|
| a widget that renders one feature's state | `features/<x>/presentation/widgets/` |
| a widget combining two features' state | `pages/<page>/widgets/` |
| a widget depending on no feature at all | `shared/ui/` |
| a business operation spanning two features | a coordinating feature — see [007](docs/decisions/007-page-vs-feature.md) |
| whether a button is enabled | the page |
| anything touching HTTP | `features/<x>/data/` or `shared/network/` |
| a route name | `shared/routing/app_routes.dart` — strings only, no widget imports |

## Rules a test enforces

Nine assertions in `test/architecture/dependency_rule_test.dart`. Breaking any of these fails the
build, so there is no need to remember them — but knowing them saves a round trip:

1. `lib/` is non-empty.
2. The feature graph is acyclic. One unidirectional barrel edge is fine; a cycle is not.
3. Nothing outside a feature imports below its barrel.
4. **A barrel never exposes a notifier provider.** Export a read-only projection and an
   intent-named action instead. `show` filters names, not capabilities.
5. Feature-internal dependencies point inward.
6. One page never imports another page.
7. `shared/` never imports `app/`, `pages/` or `features/`.
8. `features/` never imports `pages/` or `app/`.
9. `ApiClient` and `ApiException` stay in `data/` and `shared/network/`.

`test/` is exempt from rule 3 on purpose. Do not route test imports through barrels.

## Rules only review enforces

- **A page owns no business state.** It may scope a route parameter, use `ref.listen` to navigate,
  and decide whether a control is enabled. It may not `ref.watch` a feature's business state to
  build its own layout.
- **What crosses a feature edge is read-only.** The test sees the edge, not what travels on it.
- **Every `keepAlive` carries a one-line justification** at the declaration.

## Things that will waste your time otherwise

- **`riverpod_lint` warnings cannot be suppressed.** `// ignore:` and `// ignore_for_file:` do not
  reach them; they are analyzer-plugin diagnostics. Fix the structure.
- **`dependencies:` is viral and exact.** A provider or widget declares every *scoped* provider its
  subtree reaches — and declaring an unused one is also an error. `riverpod_lint` names the missing
  or surplus entry; trust it over intuition.
- **`@Dependencies` is in `package:riverpod_annotation/experimental/scope.dart`**, not the main
  barrel.
- **`AsyncValue.valueOrNull` does not exist.** Use `.value`. For a nullable value type, `hasValue`
  is the loaded test, not `value != null`.
- **Override `apiClientProvider` with `ApiClient(Duration.zero)` in widget tests**, or the fake
  transport's latency outlives the tree and the test fails on a pending timer.
- **Do not run `build_runner` for the example from the repository root.** `build.yaml` scopes the
  root build; run it inside `example/counter`.

## Changing a version

Read [docs/decisions/001-toolchain-pins.md](docs/decisions/001-toolchain-pins.md) first. The pins
are exact and they are not preference. Move the Flutter SDK, re-resolve, then re-pin from the new
lock — never hand-edit a constraint to chase a solver error.

## Changing the architecture test

Add the rule, then **prove it bites**: write the violation into `lib/`, confirm the suite fails
with that rule's own message, and revert. A new assertion that cannot fail is worse than no
assertion. The procedure and the standing record are in
[docs/decisions/004-architecture-test-scope.md](docs/decisions/004-architecture-test-scope.md).
