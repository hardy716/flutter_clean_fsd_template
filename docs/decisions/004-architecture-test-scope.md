# 004 — What the architecture test catches, and what it does not

`test/architecture/dependency_rule_test.dart` is about 300 lines of Dart with no dependencies
beyond `path`. It runs as an ordinary test, so `flutter test` and CI pick it up with no wiring.

## The nine assertions

| | Assertion | Catches |
|---|---|---|
| 1 | `lib/` is non-empty | a silently vacuous suite — with `lib/` missing, every other assertion passes by having nothing to examine |
| 2 | the feature graph is acyclic | `shipping → payment → shipping`, at any depth, with the full path in the message |
| 3 | nothing outside a feature imports its internals | any path below `features/<x>/<x>.dart` reached from elsewhere |
| 4 | a barrel never exposes a notifier provider | `export 'presentation/notifiers/…'` without a `show`, or a shown name ending in `NotifierProvider` |
| 5 | feature-internal dependencies point inward | `domain/` importing `data/` or `presentation/`; `data/` importing `presentation/` |
| 6 | one page never imports another page | the assembly layer growing its own dependency graph |
| 7 | `shared/` never depends upward | `shared/` importing `app/`, `pages/` or `features/` |
| 8 | `features/` never depends on `pages/` or `app/` | the upward edge that makes a feature unreusable |
| 9 | transport types stay in `data/` and `shared/network/` | `ApiClient` or `ApiException` reaching `presentation/` or a page |

Assertions 4, 5 and 6 were added after an external review claimed the suite had holes. Five of the
six claims were real: each violation sat in `lib/` with the suite green. Assertion 4 mattered most
— every barrel carried a comment explaining that `show` restricts names but not capabilities, and
nothing enforced it, so the repository's most distinctive property was a convention.

## What it does **not** catch

Writing this down is the point of the document. A rule you believe exists and does not is worse
than a rule you know is missing.

| Not caught | Why, and what to do |
|---|---|
| **a symbol leaking through a non-barrel re-export chain** | assertion 4 inspects barrels. `features/x/foo.dart` re-exporting a notifier, and the barrel exporting `foo.dart`, would pass. Review barrel contents |
| **what crosses a legal edge** | the test sees that `order` imports `shipping`'s barrel; it cannot see whether what crosses is read-only. Principle 3's withholding is the mechanism, review is the backstop |
| **coupling that is not a cycle** | an acyclic graph can still have every feature depending on five others. Fan-in, fan-out and change-coupling are not measured. An acyclic graph is not a low-coupling graph |
| **`part` directives** | only `import` and `export` are parsed. A `part` file is analysed as its own file, so a violation inside one is caught where it sits, but `part` is not itself treated as a dependency |
| **a `//`-like sequence inside a string literal** | comments are stripped with a regex before directives are read. That removes the false-positive class that matters (a commented-out import being reported), but it is not a Dart parser |

### The regex, specifically

Directive parsing is `^\s*(import|export)\s+([^;]+);` over comment-stripped source, with every
quoted string in the directive body resolved. That last part was a bypass until it was fixed:
reading only the first URI made a conditional import invisible.

```dart
import 'ok.dart' if (dart.library.io) '../payment/domain/entities/payment_method.dart';
```

The proper fix for all of this is the Dart `analyzer` package and a real AST walk over
`ImportDirective` / `ExportDirective` nodes. That is the right long-term shape and it is not urgent
at this size — the accepted scope is "Dart's ordinary directive syntax, with comments removed", and
the rows above are the price.

A second direction worth considering: the test adds one rule at a time, so a rule can be *missing*
without anything noticing. Inverting it — enumerate the allowed edges and reject everything else —
makes an unlisted combination fail by default. That is the structure a longer-lived version of this
file should have.

## Proving it bites

A test that never fails proves nothing. Every assertion here has been verified by writing the
violation into `lib/`, watching it fail with its own message, and reverting.

Do this in a throwaway `git worktree`, never in your working tree:

```bash
git worktree add /tmp/arch-probe HEAD && cd /tmp/arch-probe && flutter pub get
T=test/architecture/dependency_rule_test.dart
```

```bash
# 2a. ONE unidirectional barrel edge is LEGAL — this must PASS.
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
flutter test $T          # expect: All tests passed!

# 2b. Closing the loop must FAIL. Do not revert 2a first — a cycle needs both edges.
printf "import '../shipping/shipping.dart';\n" >> lib/features/payment/payment.dart
flutter test $T          # expect: the feature dependency graph must be acyclic
git checkout -- lib

# 2c. A 2-cycle cannot tell real cycle detection from a parent-only back-edge check.
#     A third feature settles it: the full path must be rendered.
mkdir -p lib/features/coupon && printf "library;\n" > lib/features/coupon/coupon.dart
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import '../coupon/coupon.dart';\n"   >> lib/features/payment/payment.dart
printf "import '../shipping/shipping.dart';\n" >> lib/features/coupon/coupon.dart
flutter test $T          # expect: … acyclic: coupon -> shipping -> payment -> coupon
git checkout -- lib && rm -rf lib/features/coupon

# 2d. The same three as a CHAIN — same edges minus the closing one — must PASS.
mkdir -p lib/features/coupon && printf "library;\n" > lib/features/coupon/coupon.dart
printf "import '../payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import '../coupon/coupon.dart';\n"   >> lib/features/payment/payment.dart
flutter test $T          # expect: All tests passed!
git checkout -- lib && rm -rf lib/features/coupon

# 2e. A cycle written with package: imports must be caught too — that is the form
#     users actually write. If you renamed the package, update the literal, or this
#     fails as a Dart resolution error rather than as the rule biting.
printf "import 'package:flutter_clean_fsd_template/features/payment/payment.dart';\n" >> lib/features/shipping/shipping.dart
printf "import 'package:flutter_clean_fsd_template/features/shipping/shipping.dart';\n" >> lib/features/payment/payment.dart
flutter test $T          # expect: … acyclic
git checkout -- lib

# 2f. A conditional import's SECOND URI was invisible until assertion 2 read them all.
printf "import 'shipping.dart' if (dart.library.io) '../payment/domain/entities/payment_method.dart';\n" >> lib/features/shipping/shipping.dart
flutter test $T          # expect: only the feature barrel is public
git checkout -- lib

# 3. From outside features/ entirely.
printf "import '../../features/shipping/domain/entities/shipping_address.dart';\n" >> lib/pages/order/order_page.dart
flutter test $T          # expect: only the feature barrel is public
git checkout -- lib

# 3b. From a sibling feature, reaching internals instead of the barrel.
printf "import '../payment/domain/entities/payment_method.dart';\n" >> lib/features/shipping/shipping.dart
flutter test $T          # expect: only the feature barrel is public
git checkout -- lib

# 4. The barrel leaking its notifier, both forms.
printf "export 'presentation/notifiers/shipping_notifier.dart';\n" >> lib/features/shipping/shipping.dart
flutter test $T          # expect: never a notifier provider
git checkout -- lib
#    …and with a show clause that names it:
#    add shippingNotifierProvider to shipping.dart's existing `show` list
#    expect: never a notifier provider

# 5. Feature-internal direction. Note the path: from data/, '../presentation/' —
#    '../../presentation/' resolves to features/presentation/ and trips rule 3 instead,
#    which is exactly the masquerade these probes are written to avoid.
printf "import '../../data/shipping_repository.dart';\n" >> lib/features/shipping/domain/entities/shipping_address.dart
flutter test $T          # expect: domain must not see data
git checkout -- lib
printf "import '../presentation/widgets/shipping_address_section.dart';\n" >> lib/features/shipping/data/shipping_repository.dart
flutter test $T          # expect: data must not see presentation
git checkout -- lib

# 6. One page importing another.
mkdir -p lib/pages/other && printf "library;\n" > lib/pages/other/other_page.dart
printf "import '../other/other_page.dart';\n" >> lib/pages/order/order_page.dart
flutter test $T          # expect: may not depend on another page
git checkout -- lib && rm -rf lib/pages/other

# 7. shared/ depending upward. Import the barrel, so this does not also trip 2 or 3
#    and muddy which assertion caught it.
printf "import '../../features/shipping/shipping.dart';\n" >> lib/shared/network/api_client.dart
flutter test $T          # expect: shared/ must not import app/, pages/ or features/
git checkout -- lib

# 8. A feature depending on app/.
printf "import '../../../app/app.dart';\n" >> lib/features/shipping/data/shipping_repository.dart
flutter test $T          # expect: features/ must not import pages/ or app/
git checkout -- lib

# 9. A transport type escaping data/.
printf "import '../../../../shared/network/api_client.dart';\n" >> lib/features/shipping/presentation/widgets/shipping_address_section.dart
flutter test $T          # expect: ApiClient/ApiException belong to data/
git checkout -- lib

# 1. The anti-vacuity guard itself. With lib/ gone, the other eight pass by
#    having nothing to examine — which is the failure mode this guard exists for.
mv lib lib_off && flutter test $T && mv lib_off lib
#    expect: only "lib/ is non-empty" fails
```

Two of these — **2a and 2d** — are expected to **pass**. They are not failures; they prove the
permission works: one unidirectional edge is legal, and the permission survives a chain rather than
only a single edge. Reading `All tests passed!` there is the test behaving correctly.

The false-positive direction matters too, and is covered: a commented-out violating import, in both
`//` and `/* */` form, must leave the suite green.

**Record.** All of the above were run at `5bba322` on Flutter 3.50.1 in a throwaway worktree, and
every one behaved as written. Two earlier attempts did not, and both were probe bugs rather than
rule bugs — a wrong relative path resolving to a feature that does not exist, which tripped
assertion 3 and looked like a pass. That is why each probe targets a file that really exists: a
Dart resolution error must never be mistaken for a rule biting.

## Related tooling

FSD's own ecosystem has [Steiger](https://feature-sliced.github.io/steiger/) for this job in the
JavaScript world, so automated structural linting is not a new idea. What is specific here is that
it costs one test file and no new tool, and that it fails a build rather than printing advice.
