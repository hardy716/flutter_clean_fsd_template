# Clean FSD for Flutter

**The executable standard for new Flutter projects.** The package is `flutter_clean_fsd_template`;
this repository is the executable form of the standard. Feature-first structure, Riverpod code
generation, and a dependency rule enforced by a test instead of by a code reviewer.

Architecture designed by hardys; this file is its only canonical home.
MIT licensed — copy it, rename it, ship it.

Copy it, rename the package, start building. A fresh clone analyzes clean and passes its tests
with no code-generation step.

> **Arriving from Feature-Sliced Design?** Clean FSD is a derivative, not canonical FSD — it folds
> six layers into four and replaces segments, for the reasons in §1. If you want the canonical
> structure, the template for it is
> **[hardy716/fsd_flutter_template](https://github.com/hardy716/fsd_flutter_template)**, and
> [`example/counter/`](example/counter/README.md) here is a canonical-FSD app rebuilt on these
> layers so the two can be read side by side.

| | |
|---|---|
| Flutter / Dart | 3.50.1 stable / 3.14.0 |
| State + DI | Riverpod 3.5.0, `@riverpod` code generation |
| Routing | `go_router` 18.1.5, name-based |
| Material | `material_ui` 1.12.0 — `package:flutter/material.dart` is deprecated after Flutter 3.47 |
| Source | 29 files under `lib/` — 22 hand-written, 7 committed `*.g.dart` |
| Tests | 16 passing across 6 files, including 6 architecture assertions |
| Reference slice | one order screen: `shipping` + `payment` features, submission in the page |
| Example app | [`example/counter/`](example/counter/README.md) — a canonical-FSD app rebuilt on these layers, same UI |

> **This file is the whole standard** — rules, rationale, traps, and reproducible verification
> commands. There is no separate `ARCHITECTURE.md`; everything lives here so that a reader who
> opens only the README has the complete picture.

---

## Contents

| | |
|---|---|
| [1. The idea in one picture](#1-the-idea-in-one-picture) | the four layers and how they stack |
| [2. Getting started](#2-getting-started) | copy → rename → run |
| [3. Commands](#3-commands) | the three you actually need |
| [4. The four layers](#4-the-four-layers) | annotated real file tree |
| [5. The dependency rule](#5-the-dependency-rule) | allowed edges, forbidden edges, full matrix |
| [6. The five principles](#6-the-five-principles) | the design, with amendments marked |
| [7. One tap, end to end](#7-one-tap-end-to-end) | read path and write path traced |
| [8. Route parameters as scoped providers](#8-route-parameters-as-scoped-providers) | the trickiest part |
| [9. Enforcement: the architecture test](#9-enforcement-the-architecture-test) | 6 rules, and proof they bite |
| [10. Toolchain and the version traps](#10-toolchain-and-the-version-traps) | why the pins are exact |
| [11. Codegen and the staleness guard](#11-codegen-and-the-staleness-guard) | why `*.g.dart` is committed |
| [12. AsyncValue rules](#12-asyncvalue-rules) | what changed in Riverpod 3 |
| [13. Testing](#13-testing) | layout, substitution, timing traps |
| [14. House conventions](#14-house-conventions) | keepAlive, file size, feature splitting |
| [15. What this is NOT](#15-what-this-is-not) | scope boundary |

---

## 1. The idea in one picture

Layer-first Clean Architecture spreads one feature's change across `data/`, `domain/` and
`presentation/` trees that live far apart — *shotgun surgery*. Feature-Sliced Design fixes the
cohesion but buys it with deep layer nesting. **Clean FSD** keeps FSD's vertical slice, drops
FSD's layer depth, and keeps Clean Architecture's dependency direction — but machine-checked by a
test instead of held by a reviewer. The depth it saves goes to two things instead: a **stateless
assembly layer** and a **dependency rule a machine checks**.

What that costs against canonical FSD, stated plainly:

| | Canonical FSD | Clean FSD |
|---|---|---|
| Layers | `app` `pages` `widgets` `features` `entities` `shared` | `app` `pages` `features` `shared` |
| Slice internals | `ui` `model` `api` `lib` segments | `data` `domain` `presentation` |
| Dependency rule | a convention, held by review | a test that fails the build ([§9](#9-enforcement-the-architecture-test)) |
| Batteries | none, by design | Riverpod codegen, `go_router`, the architecture test |

`entities/` and `widgets/` are the two layers that go. An entity layer is read-only by definition,
which forces a feature's reads and writes into different slices; dropping it lets one slice own its
whole lifecycle. A `widgets/` layer holds cross-feature UI that depends on no feature — which is
what `shared/ui/` already is. [`example/counter/`](example/counter/README.md) shows both collapses
happening to a real app.

```
                    ┌───────────────────────────────────────────────┐
                    │                    app/                       │   global wiring
                    │     router · ProviderObserver · app shell     │   one per app
                    └───────────────────────┬───────────────────────┘
                                            │  binds route name → page widget
                    ┌───────────────────────▼───────────────────────┐
                    │                   pages/                      │   route assembly
                    │   layout only · holds NO business state       │   one per screen
                    │                                               │
                    │   ┌───────────────────────────────────────┐   │
                    │   │   pages/<page>/widgets/               │   │ ← anything combining
                    │   │   cross-feature coordination          │   │   2+ features lives
                    │   └───────────────────────────────────────┘   │   HERE, never in a feature
                    └──────────┬─────────────────────┬──────────────┘
                               │ barrel only         │ barrel only
            ┌──────────────────▼───────┐   ┌─────────▼──────────────────┐
            │   features/shipping      │   │   features/payment         │  vertical slices
            │ ┌──────────────────────┐ │   │ ┌──────────────────────┐   │  one per business
            │ │ shipping.dart        │ │   │ │ payment.dart         │   │  capability
            │ │   = PUBLIC BARREL    │ │   │ │   = PUBLIC BARREL    │   │
            │ └──────────────────────┘ │   │ └──────────────────────┘   │
            │   presentation/          │   │   presentation/            │
            │   domain/                │   │   domain/                  │
            │   data/                  │   │   data/                    │
            └──────────────┬───────────┘   └───────────┬────────────────┘
                           │                           │
                           └─────────────┬─────────────┘
                    ┌────────────────────▼──────────────────────────┐
                    │                   shared/                     │   domain-free infra
                    │    network · route constants · session        │   knows nothing above
                    └───────────────────────────────────────────────┘

   features/shipping  ──▶──  features/payment     one unidirectional barrel edge: legal
   features/shipping  ◀──▶──  features/payment    a cycle: never legal, in either direction
   A feature may read another feature's barrel — read-only, one direction. Its internals are
   never reachable from outside it, and the feature graph must stay acyclic.
```

Three claims that diagram makes, each checked by a test in [§9](#9-enforcement-the-architecture-test):

```
  ✓ every arrow points DOWN            ✗ no arrow points up
  ✓ features touch shared/ freely,     ✗ no cycle in the feature graph
    and each other's barrels
  ✓ pages/ and app/ enter a feature    ✗ nothing outside a feature imports its internals
    only through its barrel
```

---

## 2. Getting started

```
  1. copy this repository
          │
  2. rename the package — three required edits, then a platform pass before you ship:
          │     a) pubspec.yaml:1                     name: flutter_clean_fsd_template  ← old value, pick your own
          │     b) 16 imports in 5 files, all under test/ (lib/ uses relative imports — zero hits):
          │          grep -rl 'package:flutter_clean_fsd_template/' test
          │     c) test/architecture/dependency_rule_test.dart:9
          │          const _package = 'flutter_clean_fsd_template';
          │          miss this and rules 2-6 go blind to package: imports in lib/ while staying green
          │
          │     before you ship, not before you build — eight platform locations:
          │          android/app/build.gradle.kts:9,24                                namespace / applicationId
          │          android/app/src/main/AndroidManifest.xml:3                        android:label
          │          android/app/src/main/kotlin/dev/buzz/flutter_clean_fsd_template/  ← directory, not just a file
          │          ios/Runner/Info.plist:18                                          CFBundleName
          │          ios/Runner.xcodeproj/project.pbxproj:376,392,409,424,556,579       PRODUCT_BUNDLE_IDENTIFIER (×6;
          │                                                                             lowerCamel — flutterCleanFsdTemplate, not snake)
          │          ios/Runner/Info.plist:10                                          CFBundleDisplayName
          │          lib/app/app.dart:22                                               MaterialApp title
          │
          │     catch-all, case- and separator-insensitive (an exact-string grep misses the lowerCamel pbxproj form):
          │          grep -rniE 'flutter[-_ ]?clean[-_ ]?fsd[-_ ]?template' . --exclude-dir=.git
          │
          │     second catch-all — covers the brand text, not the package name (chosen independently, see above):
          │          grep -rn 'Clean FSD' lib android ios
          ▼
  3. flutter pub get
          │
  4. flutter test  ──────────► expect "+16: All tests passed!"
          │
  5. replace the reference slice with your own code when you no longer need the example:
          │     lib/features/shipping/      lib/features/payment/
          │     lib/pages/order/            test/features/  test/pages/
          ▼
     keep: lib/app/   lib/shared/   test/architecture/   analysis_options.yaml   build.yaml
```

Only `android/` and `ios/` platform folders are committed. Run `flutter create --platforms=…` for
any others.

The toolchain is pinned exactly, and those pins are not preference — read
[§10](#10-toolchain-and-the-version-traps) before changing any version.

---

## 3. Commands

| Command | When | What it protects |
|---|---|---|
| `flutter analyze` | always | `riverpod_lint` runs here as an **analyzer plugin**, not as a dependency |
| `flutter test` | always | includes the 6 architecture assertions — no separate CI wiring needed |
| `dart run build_runner build && git diff --exit-code` | after editing any `@riverpod` file, before committing | the **only** thing in the toolchain that catches stale committed `*.g.dart` ([§11](#11-codegen-and-the-staleness-guard)) |

`example/counter/` is a separate package. One `flutter analyze` from the root covers both, but
`flutter test` does not reach it — run `cd example/counter && flutter test` for its 27, or neither
suite guards the other.

Two notes that cost real time to learn:

- `riverpod_lint` warnings **cannot** be suppressed with `// ignore:` or `// ignore_for_file:`.
  They are `analysis_server_plugin` diagnostics, not core-analyzer lints, and the ignore-comment
  machinery does not reach them in CLI mode. A false positive has to be fixed structurally
  ([§8](#8-route-parameters-as-scoped-providers)).
- `--delete-conflicting-outputs` is a no-op warning on `build_runner` 2.17.1
  (`"These options have been removed and were ignored"`). Harmless, useless.

---

## 4. The four layers

```
lib/
├── main.dart ······················· runApp(ProviderScope(child: App()))
│
├── app/ ──────────────────────────── GLOBAL WIRING.  May import everything below.
│   ├── app.dart ····················· HookWidget; useMemoized(buildRouter)
│   ├── router.dart ·················· the ONLY file binding a route name to a page widget
│   └── observers/logging_observer.dart
│
├── pages/ ───────────────────────── ROUTE ASSEMBLY.  Features via barrel only. No business state.
│   └── order/
│       ├── order_page.dart ·········· StatelessWidget; scopes the route param; lays out blocks
│       └── widgets/
│           ├── order_submission.dart  canSubmitOrder + submitOrderAction  ← cross-feature state
│           └── order_submit_button.dart
│
├── features/ ────────────────────── VERTICAL SLICES.  shared/ + other features' barrels (acyclic).
│   ├── shipping/
│   │   ├── shipping.dart ············ ★ PUBLIC BARREL — the only file outsiders may import
│   │   ├── data/
│   │   │   ├── shipping_repository.dart ········ concrete class; maps ApiException → ShippingFailure
│   │   │   └── shipping_remote_data_source.dart
│   │   ├── domain/entities/shipping_address.dart
│   │   └── presentation/
│   │       ├── notifiers/shipping_notifier.dart  AsyncNotifier + saveShippingAddressMutation
│   │       └── widgets/shipping_address_section.dart   owns its own loading/error/data UI
│   └── payment/ ····················· NOT "same shape": no *_remote_data_source.dart, barrel
│                                       exports a projection but no action — the shape is a
│                                       template, not a quota
│
└── shared/ ──────────────────────── DOMAIN-FREE INFRA.  Imports nothing above it.
    ├── network/api_client.dart ······ ApiClient, ApiException
    ├── routing/app_routes.dart ······ route names + path templates; plain Strings, zero widgets
    └── session/
        ├── session.dart ············· the one keepAlive provider (§14)
        └── current_order.dart ······· scoped provider for the route param (§8)
```

Relative to the original design's tree, this template flattens `data/datasources/` and
`data/repositories/` into a single `data/` — two files, and the extra depth buys nothing.
(`domain/repositories/` is gone for a different reason — amendment ⑤, below.)

| Layer | Holds | May import | Lifecycle |
|---|---|---|---|
| `app/` | router, observers, app shell | `pages/`, `features/` barrels, `shared/` | whole app |
| `pages/` | layout, cross-feature coordination | `features/` barrels, `shared/`, own `widgets/` | one route |
| `features/<x>/` | one business capability, end to end | `shared/` + other features' **barrels** (acyclic) | its own subtree |
| `shared/` | network, route constants, session | `shared/` only | whole app |

---

## 5. The dependency rule

```
    app/   ────────────────────────────────────────────────┐
      │                                                    │
      ├──────────────▶ pages/ ──────────────┐              │
      │                   │                 │              │
      │                   ▼                 │              │
      │        features/<x>  (via barrel)   │              │
      │                   │                 │              │
      │                   ▼                 ▼              ▼
      └──────────────▶ shared/ ◀────────────┴──────────────┘

    features/<x>  ────────▶  features/<y>   (via barrel — legal, as long as this stays
                                              one-directional: <y> must not import <x> back)
```

```
  FORBIDDEN — each one of these is a test failure, not a review comment

    shared/        ──✗──▶  app/   pages/   features/        "never depends upward"
    features/<x>   ──✗──▶  app/   pages/                    "never depends on pages/ or app/"
    anything       ──✗──▶  features/<y>/data|domain|presentation/…   internals, barrel or nothing
    features/<x>   ──✗──▶  features/<y> ──✗──▶ features/<x>          a cycle in the feature graph
    presentation/  ──✗──▶  shared/network/                  ApiClient stays in data/
```

Full matrix — rows import columns:

| from ↓  to → | `app/` | `pages/` | `features/<y>` **barrel** | `features/<y>` **internals** | `shared/` |
|---|---|---|---|---|---|
| `app/` | — | ✅ | ✅ | ❌ | ✅ |
| `pages/<p>/` | ❌ | ✅ own page's `widgets/` | ✅ | ❌ | ✅ |
| `features/<x>/` | ❌ | ❌ | ✅ **if acyclic** | ✅ **own only** | ✅ |
| `shared/` | ❌ | ❌ | ❌ | ❌ | ✅ |
| `test/` | ✅ | ✅ | ✅ | ✅ **exempt on purpose** | ✅ |

**A feature may import another feature's barrel, as long as the feature graph stays acyclic.**
Internals are never reachable from outside their own feature, barrel included for everyone
except that feature itself. The house preference is still to hoist cross-feature coordination to
the assembly layer by default — a direct barrel edge is for the case where one feature genuinely
owns data another needs (the original design's `User` / `features/auth` case) — see
[§6 ④](#6-the-five-principles).

**`test/` is exempt deliberately.** Tests import `data/` and notifier files directly — for example
`test/features/shipping/shipping_notifier_test.dart` reads `shippingNotifierProvider`, which the
barrel deliberately does not export. Only `lib/` is walked by the architecture test. Do not "fix"
this by routing test imports through barrels.

---

## 6. The five principles

The original design states five principles. Two are adopted as written (② and ④); the amendments
below are marked, with the reason.

### ① Pages hold no business state

A **state-ownership** rule, not a widget-class rule.

| A page MAY | A page MAY NOT |
|---|---|
| wrap `ProviderScope` for route params ([§8](#8-route-parameters-as-scoped-providers)) | `ref.watch` a feature's business state to build its own layout |
| use `Consumer` + `ref.listen` — navigate on success, error snackbars | own a feature's loading/error branching |
| compose one page-level `AsyncValue` for a single skeleton | reach into a feature's internals |

> **Amendment.** The original wording required `StatelessWidget` and banned `ref` entirely. That
> ban is too strong — `ref.listen` for navigation and `ProviderScope` for route params are both
> necessary and both harmless. It is also the wrong lever: `ConsumerWidget` by itself causes
> **zero** extra rebuilds. Rebuild scope is decided entirely by *where `ref.watch` is called*,
> which is principle ②, not ①. Riverpod 3 additionally pauses providers for off-screen widgets via
> `TickerMode`, so off-screen subscriptions are already cheaper than in 2.x.
>
> This rule is **not machine-checkable.** Code review has to hold it.

### ② Localize `ref.watch` — three tiers

The strongest part of this standard. Here is the reference screen's real tree:

```
OrderPage                              StatelessWidget   ── no ref at all
└── ProviderScope                                        ── route param enters here
    └── _OrderBody                     StatelessWidget   ── nothing to rebuild
        ├── AppBar
        │   └── Consumer ············· TIER 3 ·········· rebuilds: the title text only
        │         watch currentOrderId                   (one line of state → no new file)
        │
        ├── Column
        │   ├── ShippingAddressSection  ConsumerWidget
        │   │     watch shippingNotifier ········ TIER 1 ·· rebuilds: this block only
        │   │     watch saveShippingAddressMutation         (self-contained feature block;
        │   │                                                owns its loading/error/data UI)
        │   ├── Divider
        │   └── PaymentMethodSection    ConsumerWidget
        │         watch paymentNotifier ········· TIER 1 ·· rebuilds: this block only
        │
        └── OrderSubmitButton           ConsumerWidget
              watch canSubmitOrder ················ TIER 2 ·· rebuilds: the button only
              watch submitOrderMutation                      (combines BOTH features →
                                                              lives under pages/, not in one)
```

| Tier | Shape | Lives in | Example |
|---|---|---|---|
| 1 | self-contained feature block, owns its own loading/error/data UI | `features/<x>/presentation/widgets/` | `ShippingAddressSection` |
| 2 | combines 2+ independent features' state | `pages/<page>/widgets/` | `OrderSubmitButton` |
| 3 | one line of state — no new file, inline `Consumer` | wherever it renders | the `AppBar` title |

**Nothing in that tree can rebuild the whole screen**: no `ref.watch` exists above `_OrderBody`,
and `_OrderBody` is itself a `StatelessWidget`.

### ③ One barrel per feature is the public API

```
      OUTSIDE features/shipping          │        INSIDE features/shipping
                                         │
    pages/ · app/ · other features       │   shipping.dart  ← the only importable file
              │                          │        │
              │   may import ONLY ───────┼───────▶├── export domain/entities/shipping_address.dart
              │                          │        │
              │                          │        ├── export presentation/notifiers/… show
              │                          │        │       isShippingValidProvider
              │                          │        │       saveShippingAddressMutation
              │                          │        │
              │                          │        ├── export presentation/widgets/
              │                          │        │       shipping_address_section.dart
              ✗   anything deeper:       │        │
                  features/shipping/     │        └── WITHHELD, on purpose:
                    data/ domain/        │                shippingNotifierProvider
                    presentation/        │                ShippingRepository
                                         │                ShippingRemoteDataSource
```

> **Amendment — and this one matters.** `export … show fooNotifierProvider` does **not** restrict
> capability. It still hands callers `.notifier` and every mutating method, because `show` filters
> *names*, not *what you can do with them*. A provider meant to be read-only outside its feature
> must therefore **not be exported at all**. Export instead:
>
> - a derived read-only projection — `isShippingValidProvider`
> - an intent-named action — `saveShippingAddressMutation`
>
> The original example exported `shippingNotifierProvider` with `show`, believing that made it
> read-only. It does not.

**Enforcement is the test, not `riverpod_lint`.** `riverpod_lint` 3.2.0 ships 16 rules —
`async_value_nullable_pattern`, `avoid_build_context_in_providers`,
`avoid_public_notifier_properties`, `avoid_ref_inside_state_dispose`, `functional_ref`,
`missing_provider_scope`, `notifier_build`, `notifier_extends`,
`only_use_keep_alive_inside_keep_alive`, `prefer_keep_alive_annotation`,
`protected_notifier_properties`, `provider_dependencies`, `provider_parameters`,
`riverpod_syntax_error`, `scoped_providers_should_specify_dependencies`,
`unsupported_provider_value` — and **none of them enforces import boundaries**. That is what
[§9](#9-enforcement-the-architecture-test) is for.

### ④ Data ownership, cycles are not allowed

**Adopted as written — no amendment.** A shared entity is owned by its closest feature:
`ShippingAddress` belongs to `features/shipping`. For cross-feature **coordination state**, the
original design's rule is: a feature may read another feature's barrel — read-only providers or
entities, one direction — and feature-to-feature **cycles** are strictly forbidden. Mechanically
that is four obligations:

| | Obligation | Held by |
|---|---|---|
| i | a feature may import another feature's **barrel** | permitted — no assertion |
| ii | nothing outside a feature imports its **internals** | **test** ([§9](#9-enforcement-the-architecture-test) rule 3) |
| iii | the feature→feature graph has **no cycles** | **test** ([§9](#9-enforcement-the-architecture-test) rule 2) |
| iv | edges carry **read-only** providers/entities only | **review**, via ③'s barrel exports |

A test can see edges and cycles; it cannot see whether what crosses an edge is read-only. That is
what ③ withholding notifiers from the barrel is for.

```
   ✗ NOT A VIOLATION, JUST NOT PREFERRED      ✓ THE TEMPLATE'S DEFAULT

       features/order                          pages/order/widgets/order_submission.dart
         │          │                              │                    │
         ▼          ▼                              ▼                    ▼
    features/   features/                   isShippingValid        isPaymentMethodValid
    shipping     payment                    (read-only barrel projections)

    Two edges, no cycle — legal under ④.     Zero feature→feature edges.
    But the moment "payment needs the        features/order is legal but not built here.
    order total" too, the graph closes        The assembler owns the coordination instead,
    into a cycle and test rule 2 fails         so no edge ever has to close.
    on code that was fine yesterday.
    (classic case: cart ↔ coupon)
```

Worked example — `lib/pages/order/widgets/order_submission.dart` holds `canSubmitOrderProvider`
and `submitOrderActionProvider` itself, reading only the two features' public read-only
projections. Creating `features/order` instead would be **legal** — `features/order →
features/shipping` and `features/order → features/payment` are two edges and no cycle — but it
is a preference against, not a prohibition: it is the shortest path to a cycle the day a third
dependency appears.

### ⑤ No pass-through UseCases

A UseCase that only forwards to a single Repository method is dead formalism. `AsyncNotifier`
drives business flow directly; a UseCase is introduced only for multi-repository coordination or
real domain logic.

> **Amendment — applied consistently.** The same argument removes **single-implementation
> Repository interfaces**. `ShippingRepository` and `PaymentRepository` are concrete classes with
> **no** abstract interface, because:
>
> - `ProviderScope(overrides: [...])` already gives test substitution, and
> - Dart allows `implements` on a concrete class, so `class _FakeRepository implements
>   ShippingRepository` works unchanged.
>
> If the team later wants the compiler to forbid implementing a concrete repository, change it to
> `base class ShippingRepository` — do not reinstate an interface.

```
  layer-first Clean Architecture        this standard
  ───────────────────────────────       ─────────────────────────────
  Widget                                ConsumerWidget
    → Controller                          → AsyncNotifier  (drives the flow)
      → UseCase        (1 line)            → Repository     (concrete)
        → RepositoryInterface (1 impl)       → DataSource
          → RepositoryImpl                     → ApiClient
            → DataSource
              → ApiClient
  7 hops, 3 of them formalities          5 hops, all load-bearing
```

---

## 7. One tap, end to end

The title promises further than the code goes on purpose: the write path's terminal `submit` is a
deliberate stub (`throw UnimplementedError(...)`, `order_submission.dart:55`), not a cut corner —
a real app's `orderRepository.submit(...)` call is the one line that belongs to that app, not to
this template.

**Read path** — how the shipping block fills itself in:

```
  ShippingAddressSection                  ConsumerWidget, Tier 1
        │  ref.watch(shippingNotifierProvider)      owns loading / error / data UI
        ▼
  ShippingNotifier                        AsyncNotifier — no UseCase in between
        │  ref.watch(shippingRepositoryProvider).defaultAddress()
        ▼
  ShippingRepository                      concrete class, no interface
        │  catch ApiException → throw ShippingFailure     ← error-mapping boundary
        ▼
  ShippingRemoteDataSource
        │
        ▼
  ApiClient                               shared/network/ — ApiException never escapes data/
```

**Write path** — what "Place order" actually does:

```
  user taps "Place order"
        │
        ▼
  OrderSubmitButton                       pages/order/widgets/ — Tier 2
        │  submitOrderMutation.run(ref, …)       a Mutation, so the button shows pending
        │                                        WITHOUT clearing the displayed state
        ▼
  submitOrderActionProvider               scoped on currentOrderId
        │  re-reads canSubmitOrderProvider       ← an affordance is never a precondition;
        │  reads currentOrderIdProvider            the duplicated check is intentional
        ▼
  (a real app) orderRepository.submit(plain data pulled from both features' projections)
        │                                        it does NOT reach into either notifier
        ▼
  ApiClient                               shared/network/
```

Note what is absent from the write path: the button never touches `ShippingNotifier` or
`PaymentNotifier`. It reads projections, and it calls an intent-named action.

---

## 8. Route parameters as scoped providers

The hardest part of this architecture to get right, because principle ① forbids the easy answer
(have the page watch things and pass values down).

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

@Dependencies([currentOrderId, submitOrderAction])
class _OrderBody extends StatelessWidget { /* … */ }
```

```
  root ProviderContainer
   │
   │   currentOrderIdProvider  ──▶  THROWS UnimplementedError        ← by design, see below
   │
   └── ProviderScope                                 created by OrderPage
        │   overrides: [currentOrderIdProvider.overrideWithValue(orderId)]
        │
        └── _OrderBody            @Dependencies([currentOrderId, submitOrderAction])
             │
             ├── Consumer ──▶ currentOrderIdProvider ──▶ "order-42"            ✓
             │
             └── OrderSubmitButton      @Dependencies([submitOrderAction])
                  └── submitOrderActionProvider ──▶ reads currentOrderIdProvider  ✓
```

This is the mechanism Riverpod documents for exactly this shape
(`riverpod_annotation`'s `experimental/scope.dart`), not an improvised workaround — and it is
compatible with ① as written: `OrderPage` stays a `StatelessWidget`.

**`@Dependencies` lives in `package:riverpod_annotation/experimental/scope.dart`, not the main
`riverpod_annotation.dart` barrel.** Importing only the top-level package and writing
`@Dependencies(...)` fails with `Undefined name 'Dependencies' used as an annotation`.

### `dependencies:` is viral and exact, not approximate

List every scoped provider reached **transitively** — and *only* the scoped ones, not every
provider read. This is the table that stops the guessing:

| Declaration | reads directly | scoped provider reached | declares |
|---|---|---|---|
| `currentOrderId` | — | it **is** the scoped one | `dependencies: []` |
| `canSubmitOrder` | `isShippingValid`, `isPaymentMethodValid` — both **unscoped** | none | **nothing at all** |
| `submitOrderAction` | `currentOrderId` (inside its closure), `canSubmitOrder` | `currentOrderId` | `[currentOrderId]` |
| `OrderSubmitButton` | `canSubmitOrder`, `submitOrderAction` | `currentOrderId`, **via** `submitOrderAction` | `[submitOrderAction]` |
| `_OrderBody` | `currentOrderId` | `submitOrderAction`, **via its subtree** | `[currentOrderId, submitOrderAction]` |

Two rules fall out of that table:

1. **Declaring too much is also an error.** `riverpod_lint`'s `provider_dependencies` flags a
   declared-but-unused dependency — it caught an earlier draft that put
   `dependencies: [currentOrderId]` on `canSubmitOrder`, which never reads it.
2. **A widget declares what its whole subtree reaches**, not only what it reads itself. That is
   why `_OrderBody` lists both names while `OrderSubmitButton` lists only `submitOrderAction`.

`riverpod_lint` reports exactly which name is missing or unused. Trust it over intuition.

### Three traps verified by running the code, not by reading docs

| Trap | What actually happens |
|---|---|
| Reading an unimplemented scoped provider from the **root** container | It **throws** (wrapped in a `ProviderException`) — it does not return some other value. Assert with `expect(() => container.read(...), throwsA(anything))`, not a value comparison. |
| `tester.container()` with no argument | Requires **exactly one** `ProviderScope` in the tree. A page that wraps its own (like `OrderPage`) makes *two* once a test adds an outer one, and the no-arg form throws `"Too many elements"`. Use `tester.container(of: find.byType(MaterialApp))`. |
| `// ignore: provider_dependencies` | Does **nothing**. Both `// ignore:` and `// ignore_for_file:` were tested and left the warning in place — these are `analysis_server_plugin` diagnostics, not core-analyzer lints. |

For that last one: the only way found to satisfy a true-but-structurally-unavoidable case — a
test's `main()` reading a scoped provider directly, to prove it is scoped and not global — was to
annotate the declaration itself, `@Dependencies([currentOrderId])` above `void main() {}`.
Unusual, but it is what satisfies the plugin. Prefer fixing the real dependency list; reach for
this only when the lint's structural assumption does not match what is being tested.

---

## 9. Enforcement: the architecture test

`test/architecture/dependency_rule_test.dart` walks every non-generated file under `lib/`,
resolves every `import`/`export` target, and asserts six rules. It runs under `flutter test`, so
there is no separate CI wiring to forget.

```
                   flutter test
                        │
                        ▼
      ┌─────────────────────────────────────────────┐
      │  walk lib/**, skip *.g.dart                 │
      │  resolve every import/export to a real path │
      │  classify: app | pages | features/<x> | shared
      └──────────────────────┬──────────────────────┘
                             ▼
      ┌──────────────────────────────────────────────────────────────┐
      │ 1  lib/ is non-empty (guards against a silently vacuous suite)│
      │ 2  the feature dependency graph is acyclic                    │
      │ 3  nothing outside a feature imports its internals (barrel    │
      │    only)                                                      │
      │ 4  shared/ never depends upward                               │
      │ 5  features/ never depends on pages/ or app/                  │
      │ 6  transport types stay inside data/ and shared/network/      │
      └──────────────────────────────────────────────────────────────┘
```

**Rule 2 is vacuous in the tree as shipped.** There are currently zero feature→feature edges, so
an acyclicity check over an empty edge set passes trivially — it will keep passing right up until
someone adds an edge that closes a loop. A green suite here is not, by itself, evidence the rule
bites; [§9.1](#91-proving-the-test-actually-bites)'s probe 2a/2b is.

Which rules a machine can hold, and which a human must:

| Rule | Held by |
|---|---|
| ① pages hold no business state | **review** — not expressible as an import check |
| ② three-tier `ref.watch` localization | **review** |
| ③ barrel is the public API | **test 3** |
| ④i a feature may import another's barrel | permitted — no assertion |
| ④ii nothing outside a feature reaches its internals | **test 3** |
| ④iii the feature graph has no cycles | **test 2** — vacuous here; see note above |
| ④iv edges carry read-only providers/entities only | **review**, via ③'s barrel exports |
| ⑤ no pass-through UseCase, no 1-impl interface | **review** |
| `shared/` never upward | **test 4** |
| `features/` never imports `pages/` or `app/` | **test 5** |
| transport types stay in `data/` | **test 6** |
| the suite is not vacuous | **test 1** |

### 9.1 Proving the test actually bites

**A static-analysis test that never fails on a real violation is worse than no test at all.** That
trap was real here once: an early probe wrote `../../payment/payment.dart`, which lands *outside*
`lib/features/` entirely, so the classifier never saw it as a feature and the "violation" passed
undetected — while the full suite went red anyway from a Dart compile error, making the broken
probe look like it worked.

So get the relative depth right. From `lib/features/shipping/shipping.dart`, the sibling feature
is `../payment/payment.dart` — up **one** level. And **run the single file alone**, then read the
failure *message*, not the exit code.

```
  ✗  flutter test                                       exit code can go red for the wrong reason
  ✓  flutter test test/architecture/dependency_rule_test.dart     and read which assertion failed
```

**Run these in a private `git worktree`, never in a shared checkout.** Every probe mutates tracked
files and probe 6 removes `lib/` entirely:

```
  shared checkout                          private worktree
  ───────────────                          ────────────────
  agent A injects violation                git worktree add /tmp/ffft-probe HEAD
  agent B runs `git checkout --`  ← race   cd /tmp/ffft-probe && flutter pub get
  A's test reads a clean file                  ← required; .dart_tool is NOT shared
  ⇒ FALSELY GREEN bite-proof               …run one probe…
                                           cd - && git worktree remove --force /tmp/ffft-probe
  B runs `mv lib …` during A's test
  ⇒ A's other 5 assertions pass vacuously
```

This happened once by accident during the original verification pass. The individual results still
held — each probe's own violation message cannot be faked by a race or an empty tree — but only
because nobody's injection and nobody's `mv` collided badly enough to flip a verdict.

Probes are labeled by **rule number** (matching [§9](#9-enforcement-the-architecture-test)'s
box and "Held by" table), not by position in the script below.

```
# rule 2a. ONE unidirectional feature->feature barrel edge is now LEGAL — this must PASS.
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: +6: All tests passed!

# rule 2b. Do NOT revert 2a's edge first — a cycle needs both edges present
#    simultaneously. Closing the loop must FAIL.
printf "import '../shipping/shipping.dart';\n" >> lib/features/payment/payment.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: the feature dependency graph must be acyclic
git checkout -- lib/features/shipping/shipping.dart lib/features/payment/payment.dart

# rule 2c. A 2-cycle alone cannot tell real cycle detection apart from a DFS that only
#    checks the back-edge to its immediate parent — both catch 2b identically. A third
#    feature settles it: a 3-node CYCLE must still be caught, full path rendered.
mkdir -p lib/features/coupon
printf "library;\n" > lib/features/coupon/coupon.dart
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import '../coupon/coupon.dart';\n" >> lib/features/payment/payment.dart
printf "import '../shipping/shipping.dart';\n" >> lib/features/coupon/coupon.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: the feature dependency graph must be acyclic: coupon -> shipping -> payment -> coupon
git checkout -- lib/features/shipping/shipping.dart lib/features/payment/payment.dart
rm -rf lib/features/coupon

# rule 2d. The same three features as a chain, same edges minus the one that closes the
#    loop, must PASS — the restored permission survives a chain, not just a single edge.
mkdir -p lib/features/coupon
printf "library;\n" > lib/features/coupon/coupon.dart
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import '../coupon/coupon.dart';\n" >> lib/features/payment/payment.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: +6: All tests passed!
git checkout -- lib/features/shipping/shipping.dart lib/features/payment/payment.dart
rm -rf lib/features/coupon

# rule 2e. A cycle written with package: absolute imports must be caught too, not only
#    relative ones — hardys' own examples use the package: form, so that is the idiom a
#    user will actually write, and the resolver must not be bypassable by import style.
#    If you renamed the package (§2), update the literal below to match — a stale
#    flutter_clean_fsd_template here fails as a Dart resolution error, not as the rule biting.
printf "import 'package:flutter_clean_fsd_template/features/payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import 'package:flutter_clean_fsd_template/features/shipping/shipping.dart';\n" >> lib/features/payment/payment.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: the feature dependency graph must be acyclic
git checkout -- lib/features/shipping/shipping.dart lib/features/payment/payment.dart

# rule 3 (from outside features/ entirely — app/ or pages/ reaching internals directly)
printf "import '../../features/shipping/domain/entities/shipping_address.dart';\n" >> lib/pages/order/order_page.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: only the feature barrel is public
git checkout -- lib/pages/order/order_page.dart

# rule 3 (from a sibling feature reaching internals directly, not through the barrel —
#    this is the case the old rule 2 used to also forbid as a feature->feature edge;
#    under (b) the edge itself is legal, but only via the barrel, never like this)
printf "import '../payment/domain/entities/payment_method.dart';\n" >> lib/features/shipping/shipping.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: only the feature barrel is public
git checkout -- lib/features/shipping/shipping.dart

# rule 4 (shared/ never depends upward; import the barrel itself, so this doesn't
#    also trip rule 2 or 3 and muddy which assertion actually caught it)
printf "import '../../features/shipping/shipping.dart';\n" >> lib/shared/network/api_client.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: shared/ must not import app/, pages/ or features/
git checkout -- lib/shared/network/api_client.dart

# rule 5 (features/ never depends on pages/ or app/)
printf "import '../../../app/app.dart';\n" >> lib/features/shipping/data/shipping_repository.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: features/ must not import pages/ or app/
git checkout -- lib/features/shipping/data/shipping_repository.dart

# rule 6 (transport types stay inside data/ and shared/network/)
printf "import '../../../../shared/network/api_client.dart';\n" >> lib/features/shipping/presentation/widgets/shipping_address_section.dart
flutter test test/architecture/dependency_rule_test.dart   # expect: ApiClient/ApiException belong to data/
git checkout -- lib/features/shipping/presentation/widgets/shipping_address_section.dart

# rule 1 ("lib/ is non-empty") — the guard against a silently vacuous suite itself.
#    With lib/ absent, the other five assertions pass vacuously (no files to
#    violate anything), which is exactly the failure mode this guard exists
#    to catch.
mv lib lib_disabled_probe
flutter test test/architecture/dependency_rule_test.dart   # expect: only "lib/ is non-empty" fails; the other 5 pass vacuously
mv lib_disabled_probe lib
```

Nine of these eleven invocations fail with exactly the message quoted above and only that
assertion — import targets were chosen to resolve to real files, so a Dart compile error can
never masquerade as the rule biting. **2a and 2d are expected to PASS, by design** — they are not
failures, they are the proof that the restored permission actually works: 2a shows one
unidirectional edge is legal, 2d shows the permission survives a chain, not just a single edge.
Running 2a and reading `+6: All tests passed!` is the test behaving correctly, not a regression.

Re-verified at `516469a` on Flutter 3.50.1, in a throwaway `git worktree`: all eleven invocations
behaved exactly as described above — nine bit with the quoted message and only that assertion,
2a and 2d passed.

**Rule 2a is the one that matters most**: a test that still enforced the old blanket
feature→feature ban would fail 2b identically and look correct; only 2a — passing — proves the
permission in the rule as hardys wrote it was actually restored. **2c and 2e close the gap a
2-cycle alone leaves open**: a DFS that only checks the back-edge to its immediate parent lets
2c's 3-node cycle through undetected while still catching 2b's 2-cycle, so 2c (caught) paired with
2d (passes) is what actually distinguishes a correct cycle search from that weaker check; 2e rules
out bypassing the rule by import style, since `package:` absolute imports are the form hardys' own
examples use. Every revert returns to `+6: All tests passed!`.

Re-run these after editing the test itself.

---

## 10. Toolchain and the version traps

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

These are the versions `pub` actually resolved from intent-shaped ranges in `pubspec.yaml`, then
pinned exactly from `pubspec.lock`. They were not hand-picked — hand-solving a Riverpod +
`analyzer` + `build_runner` graph does not work.

Every one of them is, as of this writing, the latest published version. That is not a goal in
itself. It is what the floors in trap 2 forced.

### Trap 1 — `riverpod_annotation` pins `riverpod` with no caret

Its own pubspec says `riverpod: 3.5.0`, exactly. **Adopting codegen locks the core version to
whatever `riverpod_annotation` pins.** A Riverpod upgrade is therefore a deliberate task — bump
`riverpod_annotation`, re-resolve, re-pin — never a side effect of `pub upgrade`.

This is the package's standing policy, not a one-release accident: `riverpod_annotation` 4.0.2
pinned `riverpod: 3.2.1` exactly the same way.

### Trap 2 — the floors move under you, and the floor is what moves the SDK

An earlier version of this section read the constraint as a **ceiling**: the installed Dart version
capping what the stack may adopt. That is true at any single instant, and it is the wrong thing to
plan around. What actually happens over time is that the packages raise their **floors**:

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
pins have no solution at all.** `riverpod_generator` 4.0.3 requires `analyzer ^9.0.0`, while the
3.50.1 `flutter_test` forces `test_api` 0.7.14 and `matcher` 0.12.20. `pub` fails outright — there
is no degraded mode to sit in and no subset of the old pins that still resolves.

So the order is fixed: **move the Flutter SDK, then re-resolve, then re-pin from the new lock.**
Never hand-edit version numbers in `pubspec.yaml` to chase a solver error.

### Trap 3 — `riverpod_lint` resolves in a different universe

It is declared in `analysis_options.yaml`'s top-level `plugins:` key, built on
`analysis_server_plugin` — **not** `custom_lint`, which appears nowhere in this project.

```
  pubspec.yaml                         analysis_options.yaml
    dependencies:                        plugins:
      riverpod            3.5.0            riverpod_lint: 3.2.0
      riverpod_annotation 4.0.8                 │
      build_runner        2.17.1                │  resolved SEPARATELY, by the
         │                                      │  analyzer plugin host, in
         │  resolved by `flutter pub get`       ▼  ~/.dartServer/.plugin_manager/
         ▼                                 its own private pubspec + lock
    pubspec.lock                              analyzer         14.7.0
      analyzer  14.7.0                        analyzer_plugin   0.14.20
      riverpod  3.5.0                         riverpod          3.5.0
      (analyzer is transitive,                riverpod_lint     3.2.0
       via build_runner)
```

Today the two sides agree — `analyzer` 14.7.0 and `riverpod` 3.5.0 on both. **That agreement is a
coincidence, not a guarantee**, and it has not always held: under the previous pins the same two
columns read `analyzer` 9.0.0 against 12.1.0 and `riverpod` 3.2.1 against 3.3.2, read directly out
of that private lock file. The two resolutions are unrelated and never have to match.

Two consequences:

- **Pin `riverpod_lint` to an exact version**, not a caret. This migration demonstrated the hazard
  rather than predicting it: under Dart 3.11.5 a floating `^3.1.3` was capped at 3.1.4, and on
  Dart 3.14.0 the *identical* constraint resolves to 3.2.0 — a two-minor jump, pulling a newer
  `riverpod` onto the plugin side with it, with no change to any file in the repo. The exact pin is
  what makes that jump a decision instead of a surprise. (3.1.4 → 3.2.0 here was such a decision.)
- **Never write a two-bound range** such as `">=3.1.3 <3.1.6"` in the `plugins:` block. The plugin
  host re-serializes whatever is written there into its synthetic `pubspec.yaml` **unquoted**, and
  a constraint containing a space breaks that file's YAML parse
  (`Error on line 9, column 19: Expected comment or line break`). A bare caret or bare exact
  version has no space and round-trips safely. This is an upstream defect in the plugin host.

### Trap 4 — Material moved out of the SDK, and its replacement must float

Flutter 3.47 deprecated `package:flutter/material.dart` in favour of
`package:material_ui/material_ui.dart`. On 3.50.1 every Material import raises a
`deprecated_member_use` info — seven of them here — and that is enough to make `flutter analyze`
exit non-zero, which would break the promise in §1 that a fresh clone analyzes clean. `flutter
create` on 3.50.1 already emits the new import and declares the dependency, so this project
follows it rather than suppressing the diagnostic.

`material_ui` is the **one** dependency here that keeps a caret. It ships in lockstep with the
Flutter SDK — `flutter create` itself writes `^1.1.0` — so an exact pin would collide the next time
the SDK moves. The exact pins exist for the codegen graph, whose members constrain each other;
a UI package that tracks the SDK is a different problem and takes a different answer.

`package:flutter/foundation.dart` is **not** deprecated; `lib/app/observers/logging_observer.dart`
still imports it directly.

---

## 11. Codegen and the staleness guard

Generated output is **committed on purpose** — `git ls-files | grep '\.g\.dart$'` lists 7 files
and `.gitignore` has no rule for them.

```
  ✓ THIS POLICY                              ✗ THE ALTERNATIVE
    git clone                                  git clone
    flutter pub get                            flutter pub get
    flutter analyze  → clean                   dart run build_runner build   ← extra step,
    flutter test     → 16 passing              flutter analyze                  and analyze
                                               flutter test                     FAILS before it
```

A template whose first step is a codegen run is a worse template. (The older claim that
`flutter analyze` fails before codegen only holds if the `*.g.dart` files are deleted first —
a different, unstated policy, not this one.)

**The one hazard this policy creates**, and its single defence:

```
   you edit a @riverpod-annotated source file
            │
            │   and forget to regenerate
            ▼
   committed *.g.dart is now STALE
            │
            ├── flutter analyze ──▶ clean      ✗ analysis_options.yaml excludes **/*.g.dart,
            │                                     so generated files are invisible BY DESIGN
            ├── flutter test ─────▶ may pass   ✗
            │
            └── dart run build_runner build && git diff --exit-code   ✓ THE ONLY GUARD
```

Run that before committing any change to an annotated file. Non-empty diff ⇒ the committed output
was stale; stage the regenerated files. Clean diff ⇒ the committed generated code is current and
reproducible. (Verified at `516469a` on Flutter 3.50.1: `rm -rf .dart_tool/build &&
dart run build_runner build` → 14 outputs written, `git diff --exit-code` → no diff. It held the
same way at `0362dcf` on Flutter 3.41.8.)

---

## 12. AsyncValue rules

| Rule | Why |
|---|---|
| `AsyncValue.valueOrNull` **does not exist** — use `.value` | removed in riverpod 3.0 |
| `AsyncValue.copyWithPrevious` is `@internal` — do not call it | `invalid_use_of_internal_member: error` in `analysis_options.yaml` turns a violation into a build failure, which is the point |
| For a **nullable** value type, `hasValue` is the "loaded" test — not `value != null` | `.value` returns `null` both for *not loaded yet* and for *loaded as null*; `hasValue` distinguishes them. An error state has no data record, so `hasValue` is `false` there too |
| Writes that must keep the displayed value go through a `Mutation` | a hand-set `state = AsyncLoading()` discards the current value and flickers |

```
  ✗  state = const AsyncLoading();          ✓  saveShippingAddressMutation.run(ref, (tsx) async {
     state = await AsyncValue.guard(…);          await tsx.get(notifier).saveAddress(address);
                                                });
     address disappears, screen flickers,       address stays on screen; pending and error
     and the fix for it (copyWithPrevious)      are observable as mutation state
     is @internal as of riverpod 3.0
```

`Mutation` lives in `package:hooks_riverpod/experimental/mutation.dart`.

---

## 13. Testing

```
test/
├── architecture/dependency_rule_test.dart ···· the 6 rules (§9)
├── features/shipping/shipping_notifier_test.dart
├── pages/order/order_page_test.dart ·········· route-param scoping
├── pages/order/order_submission_test.dart ···· cross-feature coordination
├── shared/routing/app_routes_test.dart
└── shared/session/session_test.dart
```

The test tree mirrors **layers**, not features, because Flutter requires tests under a
package-root `test/` — `test/features/shipping/shipping_notifier_test.dart`, not
`lib/features/shipping/test/`. Documented so it is not "fixed" later.

Substitution is `ProviderContainer(overrides: [...])`, or `ProviderScope(overrides: [...])` in
widget tests. `test/` is exempt from the barrel rule ([§5](#5-the-dependency-rule)).

Two timing patterns, both found by running the tests rather than trusting a plan:

| Symptom | Cause and fix |
|---|---|
| a `StateError` wrapping the exception you expected | reading `someNotifierProvider.future` without an active `container.listen(...)` races the autoDispose scheduler. Widen the matcher to `throwsA(anything)` rather than chasing the wrapper type |
| flaky assertion across two features | a single `await Future<void>.delayed(Duration.zero)` is not enough for **two** independent async notifiers — one may resolve first. Await both: `await container.read(shippingNotifierProvider.future); await container.read(paymentNotifierProvider.future);` |

---

## 14. House conventions

### keepAlive

Hand-written providers default to `isAutoDispose = false`. **`@riverpod` codegen inverts this** —
every generated provider auto-disposes unless annotated `@Riverpod(keepAlive: true)`. So the
familiar "automatic memory release via autoDispose" claim is true only *under codegen*, and only
for providers that have not opted out.

| keepAlive provider | Justification |
|---|---|
| `sessionProvider` (`lib/shared/session/session.dart`) | identity must survive every navigation, or the app re-authenticates on each route change |

That is the entire list. Every future addition needs the same kind of one-line justification
comment at the declaration. `riverpod_lint`'s `only_use_keep_alive_inside_keep_alive` guards the
common mistake of a keepAlive provider watching an autoDispose one.

### Navigation — no `features → app` edge

```
  features/shipping                shared/routing/app_routes.dart        app/router.dart
       │                             route NAMES + path templates,          the ONLY file that
       │  context.pushNamed( ───────▶ plain Strings                ◀─────── binds a name to a
       │    AppRoutes.order, … )      zero widget imports                   page widget
       │                              zero feature imports
       ▼
  no import of app/ anywhere, and no feature imports another feature just to navigate to it
```

**Rejected alternatives:**

| Option | Why not |
|---|---|
| `go_router_builder` / `@TypedGoRoute` | the generated typed route class must reference the destination page widget to build it, dragging `pages/` into whichever layer holds the route classes. Breaks the dependency rule outright |
| callback injection from the page | verbose at every call site, and it undermines ②'s self-contained-block claim for anything that needs to navigate |

### The one `StatefulWidget`

There isn't one. `lib/app/app.dart` is a `HookWidget` using `useMemoized(buildRouter)` to hold the
`GoRouter` instance for the app's lifetime — functionally identical to a `StatefulWidget`'s
`late final` field. It holds no business state, only the router.

### Feature splitting

Split a feature when it owns more than one entity that can change independently, or when its
barrel would export more than 10 symbols. Not machine-enforced.

### File size

One public widget per file. Private `_Foo` helpers go in sibling files under a `<page>/` folder, or
inline as a `part` file, rather than growing one file past readability. **1000-line hard ceiling.**

This template uses nested directories (`features/<x>/{data,domain,presentation}/`); other projects
use `part` files for private-widget splitting. Both are permitted — a project picks one and stays
consistent.

---

## 15. What this is NOT

This is the standard for **new** Flutter projects.

```
  ✓ IN SCOPE                              ✗ OUT OF SCOPE
    a new Flutter app starts here           retrofitting an existing app
    copy, rename, build                     specifically: REPOS/buzz/mobile is
                                            NOT migrating to this structure
```

`REPOS/buzz/mobile` has 376 Dart files under `lib/`, no `pages/`, no `data`/`domain`/`presentation` split, no
codegen, and stricter feature-isolation rules that are already enforced and already clean.
Retrofitting an app that is already consistent with a *different* correct structure buys churn,
not correctness. The full argument against that retrofit is in
`PLANS/FLUTTER_PRAGMATIC_FEATURE_FIRST_REVIEW.md` §4.

Adopt this standard on the next greenfield project instead.
