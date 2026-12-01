# 003 — Four layers, not six

Canonical Feature-Sliced Design has `app`, `pages`, `widgets`, `features`, `entities`, `shared`,
with slices divided into `ui` / `model` / `api` / `lib` segments. This standard has `app`, `pages`,
`features`, `shared`, with `data` / `domain` / `presentation` inside a feature.

Two layers are gone. Here is the actual argument for each, and the condition under which it stops
holding.

## `entities/` — removed because a read-only layer splits a feature in two

An entity layer is read-only by definition: it owns the model and the read side, and mutations live
in `features/`. That forces one capability into two slices — the shape canonical FSD's own counter
example shows, where `entities/counter` holds the value and `features/counter-actions` holds
increment, decrement and reset.

With no entity layer, one slice owns its whole lifecycle: `ShippingNotifier` holds the state and
exposes the write. There is nothing left for the split to express.

**Where this gets uncomfortable.** A `User` model is wanted by profile, chat, orders and
authentication. Giving it to `features/auth` makes four features depend on authentication, and a
user's lifetime is not the session's lifetime. The honest answer is that the owner should be the
feature whose lifecycle the data actually follows — and if no feature fits, the model is shared
vocabulary and belongs in `shared/`, not in a feature with the wrong name on it.

## `widgets/` — removed because its contents already have a home

FSD's `widgets` layer holds composite UI that is more than a primitive and is reused across pages.
The test is what it depends on:

| The composite depends on | Where it goes here |
|---|---|
| nothing but Flutter and `shared/` | `shared/ui/` — which is what a `widgets/` layer would have been |
| exactly one feature | that feature's `presentation/widgets/` — a Tier 1 block |
| two or more features | a coordinating feature, or the page's `widgets/` — see [007](007-page-vs-feature.md) |

The configurable app bar in `example/counter` is the first case: it depends on no feature, so
`shared/ui/` is already correct and the extra layer bought nothing.

**Where this gets uncomfortable.** A `ProductCard` showing product data, a wishlist toggle, a
cart-add button and a discount badge depends on three or four features and is reused on search,
home and recommendations. None of the three rows above is comfortable: `shared/ui/` cannot depend
on features, one feature owning it means three inbound edges, and the page cannot own something
three pages use. That is the case a `widgets/` layer exists for, and this standard does not have a
better answer than adding one back.

## When to add a layer back

Add one when a *concrete* case forces it, not in anticipation:

- **`widgets/`** — you have composite UI reused by three or more pages that genuinely depends on
  two or more features. Add it between `pages/` and `features/`: it may import feature barrels and
  `shared/`, and nothing may import it except `pages/` and `app/`. The dependency test needs one
  new rule and one new row in the matrix.
- **`features/<x>/application/`** — a feature has multi-step coordination over several
  repositories, with retry or compensation. Add it inside that one feature only. Forcing it on
  every feature re-creates the pass-through layer [002](002-no-usecase-layer.md) removed.
- **`domain/` contracts** — see [002](002-no-usecase-layer.md).

The four layers are a good default, not a ceiling. What makes them hold is that the dependency test
describes them explicitly, so adding a layer is an edit to a test rather than a convention nobody
remembers.

## What this is not

It is not an improvement on FSD and it is not FSD. It is a derivative with a different trade:
fewer layers and a machine-checked boundary, against FSD's richer vocabulary for composition.
Readers arriving from the FSD community should take the canonical six-layer structure as the
reference and this as one opinionated reading of it.
