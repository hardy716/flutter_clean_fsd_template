# 005 — Route parameters as scoped providers, and when not to

A route parameter enters through a provider with no implementation, overridden in a
`ProviderScope` at the page boundary. The mechanism is documented in
`package:riverpod_annotation/experimental/scope.dart`; the shape is in
[architecture.md](../architecture.md#route-parameters).

## What it buys

A deeply nested widget reads `currentOrderIdProvider` instead of taking an `orderId` constructor
argument that every widget between it and the page has to thread through. That matters most for the
case this standard cares about: a Tier 1 feature block is supposed to be droppable into a page
without the page knowing anything about it, and a required constructor parameter breaks that.

## What it costs

| | Scoped provider | Family provider |
|---|---|---|
| passing the parameter | implicit, through the tree | explicit, at the call site |
| deep trees | no threading | the argument is threaded or re-read |
| reading the code | you must find the `ProviderScope` to know the value's origin | the argument is visible where it is used |
| two instances at once | separate scopes, separate subtrees | separate provider instances, no scope needed |
| test setup | override in a scope | pass the argument |
| `dependencies:` bookkeeping | **viral** — every transitive reader declares it | none |

That last row is the real price. `dependencies:` is exact and transitive: a widget declares what
its whole subtree reaches, declaring too much is also an error, and `riverpod_lint` enforces both
directions. Riverpod's own documentation describes scoping as the complex corner of the library and
expects it to improve.

There is a second cost worth naming for anyone pointing an LLM at the codebase: a reader — human or
otherwise — cannot see where a scoped value comes from without finding the override. An explicit
argument is self-describing.

## The rule

**Use a scoped provider for a screen-wide context that several independent subtrees need.** The
order id is one: the app bar title, the submit action and potentially every feature block on the
screen all want it, and none of them should take it as a parameter.

**Use a family provider for everything else**, and in particular:

- when one widget needs the value and nothing else does — pass it
- when two instances must coexist outside separate subtrees (a tablet master-detail, a desktop
  multi-window layout, two orders side by side)
- when the value identifies the data being fetched rather than the screen being shown —
  `orderProvider(orderId)` is clearer than a scoped id plus an unscoped fetch

## The trap this standard has not escaped

In the reference slice the order id is scoped, but the shipping and payment providers are **not
keyed by it**. They model "the user's default address" and "the user's default card", which is
coherent — those really are per-user, not per-order.

The moment they become per-order, two order screens showing different orders would share one
provider instance and overwrite each other. Nothing in the current structure prevents that, and no
test catches it.

The rule that does prevent it is about ownership rather than folders:

| State | Keyed by |
|---|---|
| login session | the app, or the user |
| default address, default card | the user |
| this order's address | the order id |
| text being typed | the widget |
| one submission attempt | the order id, or the attempt |

**A provider's lifetime follows what owns the data, not where the file sits.** Deciding that for
each provider is a design step, and this template demonstrates only the easy half of it.
