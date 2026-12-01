# 006 — Writes go through a Mutation, which is an experimental API

## The decision

A write that must keep its current value on screen goes through a `Mutation` rather than through
the notifier's own state.

The alternative loses the value. Setting `state = AsyncLoading()` discards what is displayed, so the
address disappears behind a spinner and comes back — a flicker on every save. The documented fix for
that, `AsyncValue.copyWithPrevious`, is `@internal` as of Riverpod 3.0, and
`analysis_options.yaml` turns `invalid_use_of_internal_member` into an error, which is the point:
the escape hatch is closed deliberately rather than left available.

A `Mutation` instead tracks the operation separately from the data. The value stays; pending and
error become observable state of their own.
`test/pages/order/order_flow_test.dart` asserts exactly that — mid-save the old address is still
rendered next to a pending indicator, and only then is it replaced.

## The risk, named

`Mutation` is exported from `package:hooks_riverpod/experimental/mutation.dart`. The `experimental/`
path is the library's own signal: this API can change in ways the package's version policy does not
otherwise permit.

Standardising every write in a template on an experimental API is a real maintenance exposure. It
is accepted here because the alternative is a worse user experience plus a deliberately blocked
workaround — but it is accepted, not ignored.

## Keeping the exposure small

The containment is that mutations appear in few places and always in the same shape:

```dart
someMutation.run(ref, (tsx) async {
  await tsx.get(someNotifierProvider.notifier).doTheThing(args);
});
```

- A mutation is declared next to the notifier it writes through, and is the only thing the barrel
  exposes for that write.
- Only code **inside** the feature calls `.run`, because `tsx.get` needs the notifier provider,
  which the barrel withholds. Outside layers can `watch` a mutation to observe pending and error,
  and that is all.
- Widgets read `MutationPending` / `MutationError` / `MutationSuccess` and nothing deeper.

If the API changes, the blast radius is the declaration site, the one `.run` call per write, and
the pattern matches in the widgets. Nothing in `data/` or `domain/` knows mutations exist.

## When not to use one

When the screen is *supposed* to lose the value. `example/counter` clears the number during a
mutation and captions it "Processing…", which is the behaviour being reproduced there — so it uses
a plain sealed state and no mutation. A `Mutation` would be the wrong tool, and its README says so.

The rule is narrower than "writes use mutations": **writes that must keep the displayed value use
mutations.**
