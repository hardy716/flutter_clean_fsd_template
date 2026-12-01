# Clean FSD — the counter example

The same app as **[hardy716/flutter_fsd_counter](https://github.com/hardy716/flutter_fsd_counter)**,
built on the four layers of [Clean FSD](../../docs/architecture.md) instead of canonical Feature-Sliced
Design. Same screens, same copy, same flows, same latencies — so the diff between the two
repositories is the architecture and nothing else.

Run them side by side. The app does not change; where the code lives does.

| | |
|---|---|
| Source | 38 files under `lib/` — 28 hand-written, 10 committed generated (7 `*.g.dart`, 3 `*.freezed.dart`) |
| Tests | 27 passing across 6 files, including the 6 architecture assertions |
| State + DI | `flutter_riverpod` 3.5.0, `@riverpod` code generation |
| Models | `freezed` 4.0.3 — sealed states and one JSON value type |
| Routing | `go_router` 18.1.5, name-based, redirecting off the session status |
| Transport | `dio` 5.11.1, wired behind `shared/network/` and deliberately unexercised |

---

## What the app does

Two screens. The home screen opens a session; the counter screen counts.

```
  /                                      /counter
  ┌─────────────────────────┐            ┌─────────────────────────┐
  │ FSD Counter App         │            │ ←   Counter          ⓘ  │
  ├─────────────────────────┤            ├─────────────────────────┤
  │          🖩              │            │     Counter is...       │
  │  Welcome to the Counter │            │      ┌───────┐          │
  │  App with FSD           │  Start     │      │   1   │          │
  │  architecture!          │  ───────▶  │      └───────┘          │
  │                         │  ~1.5 s    │     Positive! 😊        │
  │  [▶ Start Counter]      │            │  Last action: increment │
  │                         │  ◀───────  │  Updated: 14:32:05      │
  │  Clean FSD Architecture │   back      │                        │
  │  Information            │            │ [− Decrement][+ Increment]│
  │                         │            │        [↻ Reset]        │
  └─────────────────────────┘            └─────────────────────────┘
```

The router owns the relationship: it watches the session status and redirects, so neither screen
navigates by hand. Not started and heading for `/counter` sends you home; started and anywhere
else sends you to `/counter`. The back arrow stops the session, and the redirect does the rest.

Starting takes about 1.5 s (800 ms init + a 500 ms fetch + 200 ms settings). Each mutation takes
300 ms and clears the number while it runs. Nothing talks to a server: the count lives in
`CounterRepository`, and the delays stand in for latency.

## How the layers map

```
  canonical FSD                             Clean FSD
  ─────────────────────────────────         ─────────────────────────────────
  entities/counter/                         features/counter/
    model/counter.dart          ──────────▶   domain/entities/counter.dart
    model/counter_state.dart    ──────────▶   domain/entities/counter_state.dart
    api/counter_api.dart        ──────────▶   data/counter_repository.dart
    state/counter_state_notifier.dart ────▶   presentation/notifiers/counter_notifier.dart
    ui/counter_display.dart     ──────────▶   presentation/widgets/counter_display.dart
                                        ┌─▶
  features/counter-actions/             │     (folded into the same notifier
    model/counter_actions_notifier.dart ┘      and the same widgets/ folder)
    ui/{increment,decrement,reset}_button.dart

  features/counter-session/                 features/counter_session/
    model/counter_session_notifier.dart ──▶   presentation/notifiers/…
    ui/start_button.dart        ──────────▶   presentation/widgets/start_button.dart
  entities/counter/model/counter_status.dart ▶ domain/entities/counter_status.dart

  widgets/app_bars/             ──────────▶ shared/ui/configurable_app_bar.dart
  shared/{providers,ui}/        ──────────▶ shared/{network,ui}/
  pages/{home,counter}/         ──────────▶ pages/{home,counter}/      (unchanged in role)
  app/{router,theme}/           ──────────▶ app/{router,theme}.dart
```

Three things are worth reading twice.

**`entities/` disappears, and the read/write split goes with it.** Canonical FSD put the counter's
value in an `entities` slice and its mutations in a separate `counter-actions` feature, because an
entity layer is read-only by definition. Clean FSD has no entity layer, so one slice owns its whole
lifecycle: `CounterNotifier` holds the state *and* exposes `increment`/`decrement`/`reset`. The
split had nothing left to express.

**`widgets/` disappears into `shared/ui/`.** The configurable app bar was a `widgets/`-layer slice —
cross-feature UI that is more than a primitive. It depends on no feature, so `shared/ui/` is
already the right home and the extra layer bought nothing.

**`counter_status` moves to the session slice.** It describes whether a session is open, which is
the session's business, not the counter's. Keeping it here is what makes the dependency point one
way: `counter_session → counter`, with nothing pointing back.

## The one feature-to-feature edge

`features/counter_session/` imports `features/counter/counter.dart` — the **barrel**, never a path
inside it — because warming the counter is part of starting a session.

```
  app/router.dart ─────────▶ features/counter_session/counter_session.dart
                                        │
                                        ▼  the only feature → feature edge
                             features/counter/counter.dart
                                        │
  pages/counter/ ───────────────────────┘
```

One unidirectional edge is legal. A cycle is not, and nothing imports a path below a barrel. Both
are enforced by `test/architecture/dependency_rule_test.dart`, not by review — add
`import '../counter_session/counter_session.dart'` to the counter barrel and the suite fails with
the cycle spelled out.

## Commands

```bash
# from the repository root — one analyze covers the template AND this example
flutter analyze

# tests are per-package; the root run does not reach this directory
flutter test                     # the template's 16
cd example/counter && flutter test   # this example's 27

# after editing any @riverpod or @freezed source, from this directory
dart run build_runner build && git diff --exit-code
```

Generated output is committed, the same policy as the template: a fresh clone analyzes clean and
passes its tests with no code-generation step. That makes a stale `*.g.dart` or `*.freezed.dart`
possible, and the `git diff --exit-code` above is the only thing that catches it.

## Where this example deliberately differs

**Exactly one thing a user can see is different**, and it is the first row. Everything below it is
an implementation choice with identical UI.

| | What changed | Why |
|---|---|---|
| 1 | **The home architecture dialog describes Clean FSD's four layers**, and its button reads "Clean FSD Architecture Information" | The dialog documents the code the reader is looking at. Leaving the canonical five-layer text would describe a structure that is not in `lib/` |
| 2 | `CounterAction` **enum** replaces the raw action strings | `name` is already the wire value, so `Last action: increment` is unchanged, and the original's unreachable `Unsupported action:` throw is gone |
| 3 | The status notifier is **`keepAlive`** | The session notifier is `keepAlive` and reads it, which `riverpod_lint`'s `only_use_keep_alive_inside_keep_alive` rejects. That diagnostic is an `analysis_server_plugin` warning and **cannot** be silenced with `// ignore:`, so it had to be fixed structurally. Session status is app-scoped anyway |
| 4 | `freezed` **4.0.3**, not 3.2.5 | 3.2.5 does not resolve against `riverpod_generator` on Flutter 3.50.1. freezed 4's only breaking change — no `final` inside constructor parameters — does not apply here |
| 5 | `flutter_riverpod`, not `hooks_riverpod` | The template pins `hooks_riverpod` for [`Mutation`](../../docs/decisions/006-mutations-for-writes.md). This app uses neither hooks nor mutations, so the dependency would be dead weight |
| 6 | `package:material_ui/material_ui.dart` | `package:flutter/material.dart` is deprecated after Flutter 3.47 — see [trap 4](../../docs/decisions/001-toolchain-pins.md) |
| 7 | The four `widgets/app_bars/` files and their helper class became **one** file | The dropped parts were an unused `backRoute` parameter and a `Builder` that wrapped a context it already had. Rendering is identical |

### The first load, and a correction

This example keeps the first load on `CounterInitial` ("Initializing...") and uses
`CounterLoading` ("Processing...") only for mutations — and that reproduces the original exactly,
which is not what it first looks like.

The original assigns `state = CounterState.loading()` inside the bootstrap its `build()` starts.
That assignment **never takes effect**: `build()`'s returned `CounterState.initial()` overwrites
it, so a listener observes only `initial → loaded`, and "Initializing..." is what the screen
actually shows. Measured on riverpod 3.5 against the original app, not inferred — it does not
throw, it is simply dead.

So the observable behaviour is the same in both apps. The difference is that here it is
deliberate, each caption is reachable, and
`test/features/counter/counter_notifier_test.dart` asserts the first load never passes through
`CounterLoading` so it cannot drift.

### Why no `Mutation` here

The template says writes that must keep the displayed value on screen should go through a
`Mutation`, because a hand-set `AsyncLoading` discards the current value and flickers.

This screen **wants** the value gone: a mutation in flight replaces the number with
"Processing...", which is the original's behaviour and the thing being reproduced. That rule governs
writes that need the value to survive. This is not one of them, so a plain sealed state is correct
and a `Mutation` would be the wrong tool. `test/features/counter/counter_notifier_test.dart`
asserts the clearing behaviour so it cannot be "fixed" later by mistake.
