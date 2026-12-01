// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_submission.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `dependencies: [currentOrderId]` is required because the returned closure
/// reads `currentOrderIdProvider` directly.

@ProviderFor(submitOrderAction)
final submitOrderActionProvider = SubmitOrderActionProvider._();

/// `dependencies: [currentOrderId]` is required because the returned closure
/// reads `currentOrderIdProvider` directly.

final class SubmitOrderActionProvider
    extends
        $FunctionalProvider<
          Future<void> Function(),
          Future<void> Function(),
          Future<void> Function()
        >
    with $Provider<Future<void> Function()> {
  /// `dependencies: [currentOrderId]` is required because the returned closure
  /// reads `currentOrderIdProvider` directly.
  SubmitOrderActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'submitOrderActionProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[currentOrderIdProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          SubmitOrderActionProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = currentOrderIdProvider;

  @override
  String debugGetCreateSourceHash() => _$submitOrderActionHash();

  @$internal
  @override
  $ProviderElement<Future<void> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<void> Function() create(Ref ref) {
    return submitOrderAction(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$submitOrderActionHash() => r'8991b530dbc00a405ea1efbcb22003f36482e756';
