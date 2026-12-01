# 007 — What belongs to a page, and what belongs to a coordinating feature

## The problem

Clean FSD suppresses feature-to-feature coupling, which pushes anything touching two features
upward into `pages/`. Taken literally that turns a page into the place business logic accumulates,
and this repository used to do exactly that: `submitOrderAction` lived in
`pages/order/widgets/order_submission.dart`.

The argument for it was that `features/order → features/shipping` and `→ features/payment` are two
edges, and the day `payment` needs the order total the graph closes into a cycle, failing the suite
on code that was fine when it was written.

That argument is wrong in its weighting. It pays a certain cost to avoid an uncertain one:

- a business rule reachable from exactly one route. Quick-order, re-order, a deep link and a
  background retry each have to duplicate it.
- a page whose fan-out grows with every rule added — stock checks, coupon validation, point
  deduction, delivery-area checks, payment recovery, duplicate-order suppression, cart clearing.
- no home for the transport. `pages/` may not import `shared/network/`, so a submission living in a
  page has nowhere to put its repository call.

And the cycle it avoids is the thing the acyclicity test exists to catch — loudly, on the commit
that causes it, with the path printed. **An acyclic graph is not the same thing as a low-coupling
graph**, and avoiding a legal edge pre-emptively is not a coupling strategy.

So the operation moved into `features/order/`.

## The split

| Concern | Lives in | In this repository |
|---|---|---|
| laying out several features' UI | `pages/` | `order_page.dart` |
| whether a control is enabled | `pages/` | `canSubmitOrderProvider` |
| a screen-only composed loading state | `pages/` | — |
| navigating after success | `pages/` | — |
| validating a business rule | the owning feature | `submitOrderAction`'s precondition |
| coordinating two features into one operation | a coordinating feature | `features/order` |
| the transport for that operation | that feature's `data/` | `OrderRepository` |

The line is **affordance versus precondition**. `canSubmitOrder` decides whether a button looks
pressable; it is page work, it may be stale, and it can be bypassed by a test or a deep link.
`submitOrderAction` re-checks the actual values and throws if they are absent. The duplication is
intentional — an affordance is never a precondition.

## When a coordinating feature is the wrong answer

Not every cross-feature read deserves a feature:

- **two features, one boolean, one screen** — that is `canSubmitOrder`. Keep it in the page.
- **the coordination is layout** — a page-level skeleton over two `AsyncValue`s is page work.
- **it is one call with no rule in it** — a feature whose action only forwards is the pass-through
  layer [002](002-no-usecase-layer.md) removed, wearing a different hat.

Create one when there is a **named business operation** with its own preconditions, its own
failure mode, and more than one plausible caller.

## If the graph does close

When `payment` eventually needs the order total, the suite fails and names the cycle. The options
at that point, in order of preference:

1. **Move the shared concept down.** If both features need an order total, the total is not
   payment's and not order's — it is shared vocabulary, and it belongs in `shared/` or in a feature
   neither depends on.
2. **Invert the edge.** Have `order` hand the total to `payment` as an argument rather than
   `payment` reaching for it.
3. **Hoist to the page.** Put the coordination back in the assembly layer for that one screen,
   accepting the reusability cost knowingly.

What you do not do is delete the assertion.

## Scaling signal

Fan-out is not measured by anything here. If a page or a coordinating feature grows past roughly
four feature dependencies, that is the moment to look at whether the capability boundaries are
right — not to add a layer. The useful metrics, none of which this template collects, are fan-in,
fan-out, dependency depth, public-API size, and which features actually get edited together.
