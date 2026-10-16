# Pragmatic Feature-First Architecture (Riverpod)

This is the executable standard for **new** Flutter projects. It is not a migration target for
`REPOS/buzz/mobile` — see §13.

## 1. Toolchain

| Thing | Value |
|---|---|
| Flutter | 3.41.8 stable |
| Dart | 3.11.5 |
| `riverpod` | 3.2.1 |
| `riverpod_annotation` | 4.0.2 |
| `riverpod_generator` | 4.0.3 |
| `hooks_riverpod` | 3.3.1 |
| `flutter_hooks` | 0.21.3+1 |
| `go_router` | 17.5.0 |
| `build_runner` | 2.15.1 |
| `riverpod_lint` (analyzer plugin, not a dependency) | 3.1.4 |

These are the versions `pub` actually resolved from the intent-shaped ranges in `pubspec.yaml`
(`flutter pub get`, then pinned exactly from `pubspec.lock`) — not hand-picked. Four things to
know before touching this block:

1. **`riverpod_annotation` pins `riverpod` with no caret** (`riverpod: 3.2.1` exactly in its own
   pubspec). Adopting codegen locks the core version to whatever `riverpod_annotation` pins.
   Riverpod upgrades are therefore a deliberate task — bump `riverpod_annotation`, re-resolve,
   re-pin — never a side effect of `pub upgrade`.
2. **The next riverpod line is gated by the Dart SDK, not preference.** `riverpod` 3.4.x,
   `riverpod_annotation` 4.0.5+, `riverpod_generator` 4.0.6+ and `hooks_riverpod` 3.4.x all
   require `sdk: ^3.12.0`; `riverpod_lint` 3.1.6+ requires Dart `>=3.12.0`. `go_router` 18.x
   requires Flutter `>=3.44.0`. Moving this stack up means moving the Flutter SDK first, not
   editing `pubspec.yaml` first.
3. **`riverpod_lint` is an analyzer plugin declared in `analysis_options.yaml`'s top-level
   `plugins:` key, never a `pubspec.yaml` dependency.** It is built on `analysis_server_plugin`,
   not `custom_lint`; there is no `custom_lint` anywhere in this project.
4. **The `plugins:` block resolves in its own synthetic package, independently of the app's own
   `pub get`.** The analyzer plugin host writes a private `pubspec.yaml`/`.lock` under
   `~/.dartServer/.plugin_manager/` and resolves it separately — confirmed by inspecting that
   lock directly. Its `analyzer` version (12.1.0, as of this writing) is unrelated to the app
   side's `analyzer` (9.0.0, pulled in transitively by `build_runner`/`riverpod_generator`), so
   the two never have to agree. Consequences:
   - **Pin `riverpod_lint` to an exact version** (`riverpod_lint: 3.1.4`), not a caret. A floating
     `^3.1.3` is capped at 3.1.4 *only* because of the current Dart SDK; the day the team moves to
     Dart 3.12+, the identical config silently resolves to a newer `riverpod_lint` (pulling a
     newer `riverpod` on the plugin side too), which can add or change lints and break CI with
     **no change to any file in the repo**.
   - **Never write a two-bound range** (`">=3.1.3 <3.1.6"`) in the `plugins:` block. The plugin
     host re-serializes whatever is written there into its synthetic `pubspec.yaml`
     **unquoted**, and a constraint containing a space breaks that file's YAML parse
     (`Error on line 9, column 19: Expected comment or line break`). A bare caret or bare exact
     version has no space and round-trips safely; this is an upstream defect in the plugin host.

## 2. The dependency rule

```
app    → pages, features, shared
pages  → features, shared            (and pages/<p>/ → its own pages/<p>/widgets/)
features/<x> → shared                 (NOT other features, not even via barrel)
shared → shared only
```

This is **stricter** than a typical feature-first write-up: features may not reach each other even
through their public barrel. Cross-feature coordination lives in the assembly layer (§5).

**Enforcement:** `test/architecture/dependency_rule_test.dart` walks every non-generated file under
`lib/`, resolves every `import`/`export` target, and asserts the rule. It runs under `flutter
test`, so no separate CI wiring is needed.

**`test/` is exempt.** Tests import `data/` and notifier files directly (e.g.
`test/features/shipping/shipping_notifier_test.dart` reads `shippingNotifierProvider`, which the
barrel deliberately does not export — see §3③). Only `lib/` is walked by the architecture test.
Do not "fix" this by trying to route test imports through barrels.

**The test must be proven to bite, not just to pass.** A clean run on an already-correct tree
proves nothing; verify by temporarily breaking the rule and watching it fail, then revert. When
doing this: get the relative path depth right. `lib/features/shipping/shipping.dart` reaching
`lib/features/payment/payment.dart` is `../payment/payment.dart` (up one level, into the sibling
feature) — **not** `../../payment/payment.dart` (up two levels lands outside `lib/features/`
entirely, so the string-based check silently fails to classify it as a feature and the "violation"
goes undetected). This was caught by actually running the bite-test, not by inspection.

## 3. The five principles, as amended

**① Pages hold no business state.** This is a state-ownership rule, not a widget-class rule. A
page may wrap `ProviderScope` (for route params, §6), use `Consumer` + `ref.listen` (navigation on
success, error snackbars), and compose a single page-level `AsyncValue` for one skeleton. A page
may **not** `ref.watch` a feature's business state to build its own layout — the architecture test
cannot check this; code review must.

The performance claim belongs to ②, not ①: `ConsumerWidget` by itself causes zero extra rebuilds.
Rebuild scope is decided entirely by where `ref.watch` is called. Riverpod 3 also pauses providers
for off-screen widgets via `TickerMode`, so off-screen subscriptions are already cheaper than in
2.x.

**② `ref.watch` localization — three tiers.** The strongest part of this standard:
1. A self-contained feature block owns its own loading/error/data UI
   (`ShippingAddressSection`, `PaymentMethodSection`).
2. A widget combining two or more independent features' state lives under
   `pages/<page>/widgets/` (`OrderSubmitButton`).
3. A single line of state gets an inline `Consumer`, not a new file (the `AppBar` title in
   `_OrderBody`).

**③ Barrel as public API.** One barrel file per feature (`shipping.dart`, `payment.dart`).
`export ... show fooNotifierProvider` does **not** restrict capability — it still hands callers
`.notifier` and every mutating method, because `show` filters names, not what you can do with
them. A provider meant to be read-only from outside its feature must not be exported at all;
export a derived read-only projection (`isShippingValidProvider`) and intent-named actions
(`saveShippingAddressMutation`) instead.

**Enforcement is a test, not `riverpod_lint`.** `riverpod_lint` 3.1.4 ships 15 rules
(`async_value_nullable_pattern`, `avoid_build_context_in_providers`,
`avoid_public_notifier_properties`, `avoid_ref_inside_state_dispose`, `functional_ref`,
`missing_provider_scope`, `notifier_build`, `notifier_extends`,
`only_use_keep_alive_inside_keep_alive`, `protected_notifier_properties`, `provider_dependencies`,
`provider_parameters`, `riverpod_syntax_error`, `scoped_providers_should_specify_dependencies`,
`unsupported_provider_value`) and **none of them enforces import boundaries**. That is what §2's
test is for.

**④ Data ownership, with a cycle escape hatch.** A shared entity is owned by its closest feature.
Cross-feature coordination state — the kind that would otherwise force a cycle (the classic case
is `cart ↔ coupon`) — lives in the **assembly layer** (`pages/<page>/`), never inside either
participating feature. Worked example: `lib/pages/order/widgets/order_submission.dart` reads
`features/shipping`'s and `features/payment`'s public read-only projections and holds the
`canSubmitOrder`/`submitOrderAction` providers itself; `features/order` does not exist, on
purpose, because creating it would make `features/order → features/shipping` and
`features/order → features/payment` real edges — exactly how feature graphs become cyclic.

**⑤ No pass-through UseCases — applied consistently.** A UseCase that only forwards to a single
Repository method is dead formalism; `AsyncNotifier` drives business flow directly, and a UseCase
is introduced only for multi-repository coordination or real domain logic. The same argument
removes **single-implementation Repository interfaces** too: `ShippingRepository` and
`PaymentRepository` are concrete classes with **no** abstract interface, because
`ProviderScope(overrides: [...])` already gives test substitution, and Dart allows `implements` on
a concrete class, so test fakes (`class _FakeRepository implements ShippingRepository`) work
unchanged. If the team ever wants the compiler to forbid implementing a concrete repository,
change it to `base class ShippingRepository`, not reinstate an interface.

## 4. keepAlive policy

Hand-written providers default to `isAutoDispose = false`. **`@riverpod` codegen inverts this**:
every generated provider auto-disposes unless annotated `@Riverpod(keepAlive: true)`. The
comparison-table claim "automatic memory release via autoDispose" is true only under codegen, and
only for providers that don't opt out.

**Current keepAlive list:** `sessionProvider` (`lib/shared/session/session.dart`) only —
justified inline: identity must survive every navigation, or the app re-authenticates on each
route change. Every future addition needs the same kind of one-line justification comment.
`riverpod_lint`'s `only_use_keep_alive_inside_keep_alive` guards the common mistake of a keepAlive
provider watching an autoDispose one.

## 5. Navigation (C1) — no `features → app`

`lib/shared/routing/app_routes.dart` holds **route name constants and path templates only** —
plain `String`s, zero widget imports, zero feature imports. `lib/app/router.dart` is the **only**
file that binds a route name to a page widget. Features navigate by name
(`context.pushNamed(AppRoutes.order, ...)`), so no feature ever imports `app/`, and no feature
imports another feature just to navigate to it.

**Rejected:**
- **`go_router_builder` / `@TypedGoRoute`** — the generated typed route class has to reference the
  destination page widget to build it, which drags `pages/` into whichever layer holds the route
  classes. Breaks the dependency rule outright.
- **Callback injection from the page** — verbose at every call site, and undermines ②'s
  self-contained-block claim for anything that needs to navigate.

## 6. Route parameters into providers (C2)

The route parameter enters via a **scoped provider**, overridden in a `ProviderScope` at the page
boundary, with the consuming subtree annotated `@Dependencies`:

```dart
// shared/session/current_order.dart
@Riverpod(dependencies: [])
String currentOrderId(Ref ref) =>
    throw UnimplementedError('currentOrderIdProvider must be scoped per route');

// pages/order/order_page.dart
class OrderPage extends StatelessWidget {
  const OrderPage({required this.orderId, super.key});
  final String orderId;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [currentOrderIdProvider.overrideWithValue(orderId)],
    child: const _OrderBody(),
  );
}

@Dependencies([currentOrderId])
class _OrderBody extends StatelessWidget { ... }
```

This is the mechanism Riverpod documents for this exact shape (`riverpod_annotation`'s
`experimental/scope.dart`), not an improvised workaround, and it is compatible with ① as written —
`OrderPage` stays a `StatelessWidget`.

**`@Dependencies` lives in `package:riverpod_annotation/experimental/scope.dart`, not the main
`riverpod_annotation.dart` barrel.** Importing only the top-level package and writing
`@Dependencies(...)` fails with "Undefined name 'Dependencies' used as an annotation" — found by
actually compiling this, not by reading the plan.

**`dependencies:` is viral and exact, not approximate.** Every provider/widget that transitively
reaches a scoped provider must list it — and **only** the providers it is actually scoped on, not
every provider it reads:

- `canSubmitOrder` reads two *unscoped* feature projections (`isShippingValidProvider`,
  `isPaymentMethodValidProvider`) and never reads `currentOrderIdProvider` directly, so it
  declares **no** dependencies at all. `riverpod_lint`'s `provider_dependencies` flags a declared
  dependency that is never actually used — this caught an error in an earlier draft of this
  template that declared `dependencies: [currentOrderId]` on `canSubmitOrder` without reading it.
- `submitOrderAction` **does** read `currentOrderIdProvider` directly (inside its returned
  closure), so it declares `@Riverpod(dependencies: [currentOrderId])`.
- `OrderSubmitButton` reads `canSubmitOrderProvider` (unscoped — nothing to declare) and
  `submitOrderActionProvider` (scoped on `currentOrderId`) inside its submit callback. Its own
  `@Dependencies` list is `[submitOrderAction]` — the scoped provider it transitively reaches —
  **not** `[currentOrderId]`, which it never reads directly. `riverpod_lint` reports exactly which
  name is missing or unused; trust that over intuition.
- `_OrderBody` both reads `currentOrderIdProvider` directly (in its `AppBar` title) **and**
  contains `OrderSubmitButton` in its subtree, so it declares **both**:
  `@Dependencies([currentOrderId, submitOrderAction])`. A widget must declare every scoped
  provider reached anywhere in its subtree, not only the ones it reads itself.

**Reading an unimplemented scoped provider from the root container throws — it does not return a
different value.** Confirmed by running a test that reads `currentOrderIdProvider` on the
*root* `ProviderContainer` (outside `OrderPage`'s own override) to prove the override is scoped
to its subtree. The read throws (wrapped in a `ProviderException`); assert with
`expect(() => container.read(...), throwsA(anything))`, not a direct value comparison.

**`tester.container()` with no argument requires exactly one `ProviderScope` in the widget tree.**
Any page that (like `OrderPage`) always wraps itself in its own `ProviderScope` will have *two*
scopes once a test adds its own outer one — the no-arg form then throws `"Too many elements"`.
Target the outer, root scope explicitly: `tester.container(of: find.byType(MaterialApp))`.

**`riverpod_lint` warnings are not suppressible with `// ignore:` or `// ignore_for_file:` under
`flutter analyze`.** This was tested directly: both forms left the `provider_dependencies` warning
in place. These are `analysis_server_plugin`-contributed diagnostics, not core-analyzer lints, and
the standard ignore-comment machinery does not reach them in CLI mode. The only way found to
satisfy a true but structurally-unavoidable case (a test's `main()` reading a scoped provider
directly to prove it is scoped, not global) was to annotate the declaration itself —
`@Dependencies([currentOrderId])` above `void main() {}` — which is unusual but is what actually
satisfies the plugin's check. Prefer fixing the real dependency list (as above) over this escape
hatch; reach for it only when the lint's structural assumption (a provider/widget declaration) does
not match what's actually being tested.

## 7. Codegen

Generated output (`*.g.dart`) is committed deliberately — `git ls-files | grep '\.g\.dart$'` lists
7 files, and `.gitignore` has no rule for them. A template whose first step is a codegen run is a
worse template: a fresh clone is just `flutter pub get` followed by an analyze-clean `flutter
analyze`, no `build_runner` step required. (The older claim that `flutter analyze` fails before
codegen runs only holds if the `.g.dart` files are deleted first — that was a different,
unstated policy, not this one.)

The one hazard this policy creates: a source edit lands without a regenerate, and the committed
`.g.dart` goes stale. `analysis_options.yaml`'s `exclude: "**/*.g.dart"` will never catch this —
generated files are invisible to the analyzer by design — so nothing else in the toolchain will
either. The guard is a single staleness check, run after touching any `@riverpod`-annotated file
and before committing:

```
dart run build_runner build && git diff --exit-code
```

If `build_runner` regenerates something and the diff is non-empty, the committed `.g.dart` was
stale — stage the regenerated output. A clean diff means the committed generated code is current
and reproducible (verified at `0362dcf`: `rm -rf .dart_tool/build && dart run build_runner build`
→ 14 outputs written, `git diff --exit-code` → no diff).

Note: `--delete-conflicting-outputs` is accepted by older `build_runner` releases but is a no-op
warning (`"These options have been removed and were ignored"`) on `build_runner` 2.15.1, the
version this project resolved to. It is harmless to pass; it does nothing.

## 8. AsyncValue rules

- `AsyncValue.valueOrNull` does not exist — removed in riverpod 3.0. Use `.value`.
- `AsyncValue.copyWithPrevious` is `@internal`. Do not call it; `invalid_use_of_internal_member:
  error` in `analysis_options.yaml` turns a violation into a build failure, which is the point.
- For a **nullable** value type, `hasValue` — not `value != null` — is the "loaded" test.
  `AsyncValue.value` returns `null` both when the data hasn't loaded yet *and* when it loaded as
  `null`; `hasValue` distinguishes them. An error state has no data record, so `hasValue` is
  `false` there too.
- Writes that must preserve the currently-displayed value while running go through a `Mutation`
  (`package:hooks_riverpod/experimental/mutation.dart`), never through a hand-set
  `state = AsyncLoading()`, which discards the current value and flickers.

## 9. Testing

The test tree mirrors **layers**, not features, because Flutter requires tests under a
package-root `test/` — `test/features/shipping/shipping_notifier_test.dart`, not
`lib/features/shipping/test/`. This is documented so it is not "fixed" later.

Substitution is via `ProviderContainer(overrides: [...])` or, in widget tests,
`ProviderScope(overrides: [...])`. `test/` is exempt from the barrel rule (§2) — a test may import
a feature's `data/` or notifier file directly even though production code outside the feature may
not.

Two timing patterns worth keeping, both found by running the tests rather than trusting the plan:
- Reading `someNotifierProvider.future` without an active `container.listen(...)` can race the
  autoDispose scheduler. In the shipping error-path test this surfaced as a `StateError` wrapping
  the real thrown exception rather than the exception itself — widen the matcher
  (`throwsA(anything)`) rather than chase the exact wrapper type.
- A single `await Future<void>.delayed(Duration.zero)` is not reliable for waiting on **two**
  independent async notifiers (shipping and payment) to settle — one may resolve before the other.
  Await both explicitly: `await container.read(shippingNotifierProvider.future); await
  container.read(paymentNotifierProvider.future);`.

### 9.1 Proving the architecture test actually bites

`test/architecture/dependency_rule_test.dart` has six assertions. A static-analysis test that
never fails on a real violation is worse than no test — that trap was real once already (see the
`../../payment/payment.dart` vs `../payment/payment.dart` depth bug caught during Task 9), so every
rule below has been deliberately broken, confirmed to fail with its specific message, then
reverted. Run the single file alone, not the whole suite — a broken import can fail the suite for
the wrong reason (a Dart compile error) and read as "the architecture test caught it" when it
didn't. Re-run these after editing the test itself.

**Run these in a private `git worktree`, never in a shared checkout.** Every probe below mutates
tracked files, and probe 6 removes `lib/` entirely. If two agents (or two runs) share one working
tree, one agent's revert can erase another's injected violation before its test reads the file —
a falsely green bite-proof — and a concurrent `flutter test` run during probe 6's `mv lib ...`
sees an empty package, so the other five assertions pass vacuously: the exact trap this section
exists to catch, arriving through a door the single-checkout instructions below don't mention.
This happened once, by accident, during the original verification pass — the individual results
still held (each probe's own violation message can't be faked by a race or an empty tree), but
only because nobody's injection and nobody's `mv` collided badly enough to flip a verdict.

```
git worktree add /tmp/ffft-probe HEAD
cd /tmp/ffft-probe && flutter pub get        # required — .dart_tool is NOT shared
# ...run a probe below from inside /tmp/ffft-probe...
cd - && git worktree remove --force /tmp/ffft-probe
```

```
# 1. "no file reaches into another feature" — already proven live in Task 9 Step 3.
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: features must not import other features
git checkout -- lib/features/shipping/shipping.dart

# 2. "app/ and pages/ reach features only through the barrel"
printf "import '../../features/shipping/domain/entities/shipping_address.dart';\n" >> lib/pages/order/order_page.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: only the feature barrel is public
git checkout -- lib/pages/order/order_page.dart

# 3. "shared/ never depends upward" (import the barrel itself, so this doesn't
#    also trip rule 2 and muddy which assertion actually caught it)
printf "import '../../features/shipping/shipping.dart';\n" >> lib/shared/network/api_client.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: shared/ must not import app/, pages/ or features/
git checkout -- lib/shared/network/api_client.dart

# 4. "features/ never depends on pages/ or app/"
printf "import '../../../app/app.dart';\n" >> lib/features/shipping/data/shipping_repository.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: features/ must not import pages/ or app/
git checkout -- lib/features/shipping/data/shipping_repository.dart

# 5. "transport types stay inside data/ and shared/network/"
printf "import '../../../../shared/network/api_client.dart';\n" >> lib/features/shipping/presentation/widgets/shipping_address_section.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: ApiClient/ApiException belong to data/
git checkout -- lib/features/shipping/presentation/widgets/shipping_address_section.dart

# 6. "lib/ is non-empty" — the guard against a silently vacuous suite itself.
#    With lib/ absent, the other five assertions pass vacuously (no files to
#    violate anything), which is exactly the failure mode this guard exists
#    to catch.
mv lib lib_disabled_probe
flutter test test/architecture/dependency_rule_test.dart   # expect: only "lib/ is non-empty" fails; the other 5 pass vacuously
mv lib_disabled_probe lib
```

All six reproduced on `0362dcf`: each break fails with exactly the message quoted above and only
that assertion (import targets were chosen to resolve to real files so a Dart compile error can
never masquerade as the rule biting); every revert returns to `+6: All tests passed!`.

## 10. The one `StatefulWidget`

There isn't one — `lib/app/app.dart` is a `HookWidget` using `useMemoized(buildRouter)` to hold the
`GoRouter` instance for the app's lifetime, functionally identical to a `StatefulWidget`'s `late
final` field. This was the adopted default (matching the house idiom —
`HookConsumerWidget`/`HookWidget` over `StatefulWidget` in `REPOS/buzz/mobile`) since no objection
came back when it was raised. It holds no business state, only the router.

## 11. Feature splitting

Split a feature when it owns more than one entity that can change independently, or when its
barrel would export more than 10 symbols. Not machine-enforced.

## 12. File size

One public widget per file. Private `_Foo` helpers go in sibling files under a `<page>/` folder (or
inline as a `part` file) rather than growing one file past readability. 1000-line hard ceiling,
matching `REPOS/buzz/AGENTS.md:588-596`. This template uses nested directories
(`features/<x>/{data,domain,presentation}/`) where `buzz/mobile` uses `part` files for
private-widget splitting — both are permitted, but a project should pick one and be consistent.

## 13. What this is NOT

This is the standard for **new** Flutter projects. `REPOS/buzz/mobile` (376 Dart files, no
`pages/`, no `data`/`domain`/`presentation` split, no codegen, stricter existing feature-isolation
rules already enforced and already clean) is **not migrating** to this structure. See
`PLANS/FLUTTER_PRAGMATIC_FEATURE_FIRST_REVIEW.md` §4 for the full argument against a retrofit.
