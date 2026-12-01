# 002 — No UseCase layer, no single-implementation repository interface

## The decision

A UseCase that forwards one call to one repository method is removed. An `AsyncNotifier` calls the
repository directly. The same argument removes abstract repository interfaces that have exactly one
implementation: `ShippingRepository`, `PaymentRepository` and `OrderRepository` are concrete
classes.

Tests substitute them anyway — `ProviderContainer(overrides: [...])` replaces the provider, and
Dart lets `class _Fake implements ShippingRepository` work against a concrete class without any
`abstract` declaration.

## What this costs, stated plainly

**This standard gives up enforced dependency inversion.** `ShippingNotifier` — a
`presentation/` type — imports `data/shipping_repository.dart` and depends on the concrete class.
The arrow points outward, from policy to infrastructure, which is the thing Clean Architecture's
dependency rule exists to prevent.

Testability and dependency inversion are not the same property, and it is worth being exact about
which one is present here:

```
  what this standard has                 what dependency inversion would add
  ──────────────────────                 ───────────────────────────────────
  substitutable at runtime               the consumer declares the contract it needs
  (provider override)                    the implementation satisfies it
  fake-able in tests                     policy compiles without infrastructure present
  (implicit interfaces)                  infrastructure can be replaced per build/package
```

So: **this is a pragmatic layered architecture that borrows Clean Architecture's direction inside a
feature, not a strict Clean Architecture.** The documentation says "keeps Clean Architecture's
dependency direction", and that phrasing is deliberate — the direction, not the inversion.
Flutter's own architecture guidance does recommend an abstract repository class, and this standard
knowingly differs from it.

## When to reinstate an interface

Not "always", and not "never". The question is whether a second implementation is a real prospect
or a ceremonial one:

| Situation | Recommendation |
|---|---|
| single data source, straightforward CRUD | concrete class |
| swapping remote for local, or a cache in front | introduce an interface |
| offline-first with a sync model | introduce an interface |
| a domain policy that must compile without any infrastructure | put the contract in `domain/`, implement it in `data/` |
| the implementation is replaced per flavour, platform or package | explicit interface |
| you want the compiler to forbid a fake implementing it | `base class`, not an interface |

The last row matters: if the goal is only to stop accidental `implements`, `base class
ShippingRepository` achieves it without reintroducing a one-implementation abstraction.

A domain-owned contract looks like this, and the architecture test already permits it —
`domain/` may be imported by both `data/` and `presentation/`, and imports neither:

```
  features/shipping/
    domain/
      entities/shipping_address.dart
      shipping_gateway.dart          ← abstract, owned by the consumer
    data/
      shipping_repository.dart       ← implements ShippingGateway
```

## Why the UseCase removal is less contested

A pass-through UseCase adds a hop with no decision in it. Every reader following a call has to open
one more file to learn nothing. Flutter's guidance introduces a domain layer when there is logic to
put in it, which is the same position stated from the other side: add the layer when it earns its
place, not before.

The point of both removals is the same — **remove indirection that holds no decision** — and the
reason they are listed separately is that one of them has a cost worth naming.
