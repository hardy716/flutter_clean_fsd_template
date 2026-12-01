// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_submission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the submit button should be enabled.
///
/// This is a **UI affordance**, which is why it lives with the page that draws
/// the button rather than in `features/order/`. The business precondition is a
/// different thing and lives inside `submitOrderAction`, checked against the
/// values themselves — see the note there on why the two are not merged.
///
/// It reads only the two features' read-only validity projections, so it is
/// not itself scoped and does not declare `dependencies: [currentOrderId]`.
/// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
/// dependency, which is how that was caught.

@ProviderFor(canSubmitOrder)
final canSubmitOrderProvider = CanSubmitOrderProvider._();

/// Whether the submit button should be enabled.
///
/// This is a **UI affordance**, which is why it lives with the page that draws
/// the button rather than in `features/order/`. The business precondition is a
/// different thing and lives inside `submitOrderAction`, checked against the
/// values themselves — see the note there on why the two are not merged.
///
/// It reads only the two features' read-only validity projections, so it is
/// not itself scoped and does not declare `dependencies: [currentOrderId]`.
/// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
/// dependency, which is how that was caught.

final class CanSubmitOrderProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the submit button should be enabled.
  ///
  /// This is a **UI affordance**, which is why it lives with the page that draws
  /// the button rather than in `features/order/`. The business precondition is a
  /// different thing and lives inside `submitOrderAction`, checked against the
  /// values themselves — see the note there on why the two are not merged.
  ///
  /// It reads only the two features' read-only validity projections, so it is
  /// not itself scoped and does not declare `dependencies: [currentOrderId]`.
  /// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
  /// dependency, which is how that was caught.
  CanSubmitOrderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canSubmitOrderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canSubmitOrderHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return canSubmitOrder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$canSubmitOrderHash() => r'28b4c7ee0570f62a795e72c824315e300ed758f9';
