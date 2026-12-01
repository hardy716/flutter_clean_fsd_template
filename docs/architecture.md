# The architecture

Four layers, one public file per feature, and a dependency rule a test enforces. This document is
the standard itself. Day-to-day rules live in [conventions.md](conventions.md); the reasoning
behind each contested choice lives in [decisions/](decisions/).

---

## The idea

Layer-first Clean Architecture puts `data/`, `domain/` and `presentation/` at the top of the tree.
One feature's change then lands in three directories that sit far apart — *shotgun surgery*.
Feature-Sliced Design fixes that by slicing vertically, and pays for it with six layers and a
segment vocabulary.

Clean FSD keeps FSD's vertical slice, keeps Clean Architecture's inward dependency direction, and
spends the depth it saves on two things instead:

- a **stateless assembly layer**, so no screen owns business state, and
- a **dependency rule a machine checks**, so the structure survives contact with a deadline.

```
            ┌─────────────────────────────────────────────┐
  app/      │  router · observers · composition root      │  may import everything below
            └─────────────────────┬───────────────────────┘
                                  │
            ┌─────────────────────▼───────────────────────┐
  pages/    │  one route each: layout and affordances     │  features via barrel only
            └─────────────────────┬───────────────────────┘
                                  │
            ┌─────────────────────▼───────────────────────┐
  features/ │  one capability each, end to end            │  shared/ + other barrels, acyclic
            │  data/ · domain/ · presentation/            │
            └─────────────────────┬───────────────────────┘
                                  │
            ┌─────────────────────▼───────────────────────┐
  shared/   │  network · route names · session · ui       │  imports nothing above it
            └─────────────────────────────────────────────┘
```

Against canonical FSD: `entities/` and `widgets/` are gone, and slice internals are
`data`/`domain`/`presentation` rather than `ui`/`model`/`api`/`lib` segments. Why, and when to add
a layer back, is [decision 003](decisions/003-four-layers.md).

---

## The tree

```
lib/
├── main.dart ······················· runApp(ProviderScope(child: App()))
│
├── app/
│   ├── app.dart ····················· holds the GoRouter for the app's lifetime
│   ├── router.dart ·················· the ONLY file binding a route name to a page widget
│   └── observers/logging_observer.dart
│
├── pages/
│   └── order/
│       ├── order_page.dart ·········· scopes the route parameter; lays out blocks
│       └── widgets/
│           ├── order_submission.dart  canSubmitOrder — whether the button is enabled
│           └── order_submit_button.dart
│
├── features/
│   ├── shipping/
│   │   ├── shipping.dart ············ ★ the only file outsiders may import
│   │   ├── data/
│   │   │   ├── shipping_repository.dart ········ maps ApiException → ShippingFailure
│   │   │   └── shipping_remote_data_source.dart
│   │   ├── domain/entities/shipping_address.dart
│   │   └── presentation/
│   │       ├── notifiers/shipping_notifier.dart
│   │       └── widgets/shipping_address_section.dart
│   ├── payment/ ····················· deliberately NOT the same shape: no data source, no
│   │                                   write path. The structure is a template, not a quota
│   └── order/ ······················· the cross-feature operation: build a request from both
│                                       features' projections and post it
│
└── shared/
    ├── network/api_client.dart ······ ApiClient, ApiException, apiClientProvider
    ├── routing/app_routes.dart ······ route names and path templates; plain Strings
    └── session/
        ├── session.dart ············· the one keepAlive session provider
        └── current_order.dart ······· the scoped route parameter
```

| Layer | Holds | May import | Lifetime |
|---|---|---|---|
| `app/` | router, observers, app shell | `pages/`, feature barrels, `shared/` | the app |
| `pages/` | layout, affordances, navigation | feature barrels, `shared/`, its own `widgets/` | one route |
| `features/<x>/` | one capability, end to end | `shared/` and other feature **barrels**, acyclic | its own subtree |
| `shared/` | network, route names, session, ui | `shared/` only | the app |

---

## The dependency rule

```
    app/ ───────────────────────────────────────────────┐
      │                                                 │
      ├────────────▶ pages/ ─────────────┐              │
      │                 │                │              │
      │                 ▼                │              │
      │     features/<x>  via barrel     │              │
      │                 │                │              │
      │                 ▼                ▼              ▼
      └────────────▶ shared/ ◀───────────┴──────────────┘

    features/<x> ───────▶ features/<y>   via barrel, one direction, no cycle
```

Rows import columns:

| from ↓ to → | `app/` | `pages/` | `features/<y>` barrel | `features/<y>` internals | `shared/` |
|---|---|---|---|---|---|
| `app/` | — | yes | yes | no | yes |
| `pages/<p>/` | no | its own `widgets/` only | yes | no | yes |
| `features/<x>/` | no | no | yes, if acyclic | its own only | yes |
| `shared/` | no | no | no | no | yes |
| `test/` | yes | yes | yes | yes — exempt on purpose | yes |

Inside a feature the direction is inward: `presentation/` and `data/` may both see `domain/`, and
`domain/` sees neither of them.

**Nine assertions hold this**, not a review checklist. What each one catches — and the four things
it deliberately does not — is [decision 004](decisions/004-architecture-test-scope.md).

`test/` is exempt deliberately. Tests import notifiers and repositories directly, because
substituting a repository is the whole technique. Only `lib/` is walked. Do not "fix" this by
routing test imports through barrels.

---

## Principle 1 — pages hold no business state

A rule about **state ownership**, not about which widget class you use.

| A page may | A page may not |
|---|---|
| wrap a `ProviderScope` for route parameters | `ref.watch` a feature's business state to build its own layout |
| use `Consumer` and `ref.listen` — navigate on success, show a snackbar | own a feature's loading or error branching |
| decide whether a button is enabled | reach into a feature's internals |

`ConsumerWidget` by itself causes no extra rebuilds — what decides rebuild scope is *where
`ref.watch` is called*, which is principle 2. So this principle does not ban `ref`, and it does
not require `StatelessWidget`.

It is also **not machine-checkable**. Review has to hold it.

---

## Principle 2 — localize `ref.watch`

The reference screen's real tree:

```
OrderPage                             no ref at all
└── ProviderScope                     the route parameter enters here
    └── _OrderBody                    nothing of its own to rebuild
        ├── AppBar
        │   └── Consumer ··········· TIER 3 ··· rebuilds the title text only
        │         watch currentOrderId
        │
        ├── ShippingAddressSection ·· TIER 1 ··· rebuilds this block only
        │         watch shippingNotifier, saveShippingAddressMutation
        │
        ├── PaymentMethodSection ···· TIER 1 ··· rebuilds this block only
        │         watch paymentNotifier
        │
        └── OrderSubmitButton ······· TIER 2 ··· rebuilds the button only
                  watch canSubmitOrder, submitOrderMutation
```

| Tier | Shape | Lives in | Example |
|---|---|---|---|
| 1 | self-contained feature block, owns its own loading/error/data UI | `features/<x>/presentation/widgets/` | `ShippingAddressSection` |
| 2 | combines two or more features' state | `pages/<page>/widgets/` | `OrderSubmitButton` |
| 3 | one line of state — no new file, an inline `Consumer` | wherever it renders | the `AppBar` title |

**No provider in that tree rebuilds the whole screen**, because no `ref.watch` sits above
`_OrderBody`. That is a claim about provider-driven rebuilds only: a theme change, a media-query
change or a parent rebuild still rebuilds the subtree, and this structure does nothing about those.
Nor is it a measured performance claim — it is a scope claim.

---

## Principle 3 — one barrel per feature is the public API

```
    OUTSIDE features/shipping        │  INSIDE features/shipping
                                     │
  pages/ · app/ · other features     │  shipping.dart   ← the only importable file
            │                        │       │
            │  may import ONLY ──────┼──────▶├── ShippingAddress
            │                        │       ├── shippingAddressProvider      read-only value
            │                        │       ├── isShippingValidProvider      read-only derived
            │                        │       ├── saveShippingAddressMutation  observable action
            │                        │       └── ShippingAddressSection       the widget
            ✗  anything deeper       │       │
               data/ domain/         │       └── WITHHELD on purpose:
               presentation/         │              shippingNotifierProvider
                                     │              ShippingRepository
                                     │              ShippingRemoteDataSource
```

**`export … show fooNotifierProvider` does not make a provider read-only.** `show` filters names,
not capabilities: a caller still gets `.notifier` and every mutating method on it. A provider meant
to be read-only outside its feature must not be exported at all. Export instead a derived
projection, and an intent-named action.

This used to be a convention. It is now one of the nine assertions: a barrel that exports a
`notifiers/` file without a `show` clause, or shows a name ending in `NotifierProvider`, fails the
suite.

`riverpod_lint`'s sixteen rules do not include an import-boundary rule. That is what the
architecture test is for.

---

## Principle 4 — data ownership, and no cycles

An entity is owned by its closest feature: `ShippingAddress` belongs to `features/shipping`.

A feature may import another feature's barrel. One direction. No cycles. Four obligations fall out:

| | Obligation | Held by |
|---|---|---|
| i | a feature may import another feature's **barrel** | permitted, no assertion needed |
| ii | nothing outside a feature imports its **internals** | the test |
| iii | the feature graph has **no cycles** | the test |
| iv | what crosses an edge is **read-only** | principle 3's withholding, plus review |

A test can see edges and cycles. It cannot see whether what crosses an edge is read-only — which
is exactly why the barrel withholds notifiers.

The live example: `features/order` imports both `features/shipping` and `features/payment` through
their barrels, reading value projections to build an `OrderRequest`. Two edges, no cycle. If
`payment` ever needs the order total, the graph closes and the suite fails on the commit that does
it, naming the cycle. Deciding what belongs in a coordinating feature versus in the page is
[decision 007](decisions/007-page-vs-feature.md).

---

## Principle 5 — no pass-through indirection

A UseCase that forwards one call to one repository method is dead formalism. An `AsyncNotifier`
drives the flow directly:

```
  layer-first Clean Architecture        this standard
  ──────────────────────────────        ─────────────────────────
  Widget                                ConsumerWidget
   → Controller                          → AsyncNotifier
     → UseCase            (1 line)        → Repository   (concrete)
       → RepositoryInterface (1 impl)      → DataSource
         → RepositoryImpl                   → ApiClient
           → DataSource
             → ApiClient
  7 hops, 3 of them formalities          5 hops, all load-bearing
```

The same argument removes single-implementation repository **interfaces** — and that is a
deliberate trade, not a free win: it means this standard gives up enforced dependency inversion.
What it costs, and when to reinstate an interface anyway, is
[decision 002](decisions/002-no-usecase-layer.md).

---

## One tap, end to end

**Read path** — how the shipping block fills itself in:

```
  ShippingAddressSection          Tier 1 widget; owns loading / error / data UI
        │  watch shippingNotifierProvider
        ▼
  ShippingNotifier                AsyncNotifier — nothing in between
        │  watch shippingRepositoryProvider → defaultAddress()
        ▼
  ShippingRepository              concrete class
        │  catch ApiException → throw ShippingFailure      ← error-mapping boundary
        ▼
  ShippingRemoteDataSource
        │
        ▼
  ApiClient                       shared/network/ — ApiException never escapes data/
```

**Write path** — what "Place order" does:

```
  user taps "Place order"
        │
        ▼
  OrderSubmitButton               pages/order/widgets/ — Tier 2
        │  submitOrderMutation.run(ref, …)    pending state without clearing the screen
        ▼
  submitOrderActionProvider       features/order/ — scoped on currentOrderId
        │  reads shippingAddressProvider, paymentMethodProvider   ← values, not notifiers
        │  refuses if either is null                              ← the real precondition
        ▼
  OrderRepository                 catch ApiException → throw OrderFailure
        │
        ▼
  ApiClient
```

The button never touches `ShippingNotifier` or `PaymentNotifier`. It reads projections and calls an
intent-named action. `canSubmitOrder` decides only whether the button is enabled; the action
re-checks the values itself, because an affordance is never a precondition.

---

## Route parameters

The route parameter enters through a **scoped provider**, overridden in a `ProviderScope` at the
page boundary:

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

`dependencies:` is **viral and exact**: list every scoped provider reached transitively, and only
the scoped ones.

| Declaration | reads | scoped provider reached | declares |
|---|---|---|---|
| `currentOrderId` | — | it **is** the scoped one | `dependencies: []` |
| `canSubmitOrder` | two unscoped projections | none | nothing |
| `submitOrderAction` | `currentOrderId`, both value projections | `currentOrderId` | `[currentOrderId]` |
| `OrderSubmitButton` | `canSubmitOrder`, `submitOrderAction` | `currentOrderId` via `submitOrderAction` | `[submitOrderAction]` |
| `_OrderBody` | `currentOrderId` | `submitOrderAction` via its subtree | both |

Declaring too much is also an error — `riverpod_lint`'s `provider_dependencies` flags an unused
declaration, and a widget declares what its whole subtree reaches, not only what it reads.

`@Dependencies` lives in `package:riverpod_annotation/experimental/scope.dart`, not the main
barrel. Importing only the top-level package fails with
`Undefined name 'Dependencies' used as an annotation`.

This pattern is not free, and it is not always the right answer — when to prefer a family provider
instead is [decision 005](decisions/005-scoped-route-params.md).

---

## Navigation

```
  features/shipping          shared/routing/app_routes.dart       app/router.dart
       │                      route names and path templates,       the only file that
       │  pushNamed( ────────▶ plain Strings, no widgets,   ◀─────── binds a name to a
       │    AppRoutes.order )  no feature imports                    page widget
       ▼
  no feature imports app/, and no feature imports another feature just to navigate to it
```

Two alternatives were rejected:

| Option | Why not |
|---|---|
| `go_router_builder` / `@TypedGoRoute` | the generated route class references the destination widget, dragging `pages/` into whichever layer holds the route classes — it breaks the dependency rule outright |
| callbacks injected from the page | verbose at every call site, and it undoes principle 2's self-contained blocks for anything that navigates |

---

## Scope

This is a standard for **new** projects. Retrofitting an application that is already consistent
with a different, coherent structure buys churn rather than correctness — the cost is paid in every
file and the benefit arrives only once the migration is complete. Adopt it on the next greenfield
project instead, or adopt one piece of it (the architecture test is the piece that stands alone).
