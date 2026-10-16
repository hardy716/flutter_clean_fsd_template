// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_order.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The order currently being viewed.
///
/// This provider has no implementation on purpose: it is **scoped**. Any page
/// that uses order-scoped state must override it in a `ProviderScope`:
///
/// ```dart
/// ProviderScope(
///   overrides: [currentOrderIdProvider.overrideWithValue(orderId)],
///   child: const _OrderBody(),
/// )
/// ```
///
/// `@Riverpod(dependencies: [])` declares "this provider may be scoped"
/// (riverpod_annotation 4.0.2, src/riverpod_annotation.dart:57). Every
/// provider or widget that reads it must declare it in turn — either
/// `@Riverpod(dependencies: [currentOrderId])` for providers or
/// `@Dependencies([currentOrderId])` for widgets. `riverpod_lint`'s
/// `scoped_providers_should_specify_dependencies` enforces this.

@ProviderFor(currentOrderId)
final currentOrderIdProvider = CurrentOrderIdProvider._();

/// The order currently being viewed.
///
/// This provider has no implementation on purpose: it is **scoped**. Any page
/// that uses order-scoped state must override it in a `ProviderScope`:
///
/// ```dart
/// ProviderScope(
///   overrides: [currentOrderIdProvider.overrideWithValue(orderId)],
///   child: const _OrderBody(),
/// )
/// ```
///
/// `@Riverpod(dependencies: [])` declares "this provider may be scoped"
/// (riverpod_annotation 4.0.2, src/riverpod_annotation.dart:57). Every
/// provider or widget that reads it must declare it in turn — either
/// `@Riverpod(dependencies: [currentOrderId])` for providers or
/// `@Dependencies([currentOrderId])` for widgets. `riverpod_lint`'s
/// `scoped_providers_should_specify_dependencies` enforces this.

final class CurrentOrderIdProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// The order currently being viewed.
  ///
  /// This provider has no implementation on purpose: it is **scoped**. Any page
  /// that uses order-scoped state must override it in a `ProviderScope`:
  ///
  /// ```dart
  /// ProviderScope(
  ///   overrides: [currentOrderIdProvider.overrideWithValue(orderId)],
  ///   child: const _OrderBody(),
  /// )
  /// ```
  ///
  /// `@Riverpod(dependencies: [])` declares "this provider may be scoped"
  /// (riverpod_annotation 4.0.2, src/riverpod_annotation.dart:57). Every
  /// provider or widget that reads it must declare it in turn — either
  /// `@Riverpod(dependencies: [currentOrderId])` for providers or
  /// `@Dependencies([currentOrderId])` for widgets. `riverpod_lint`'s
  /// `scoped_providers_should_specify_dependencies` enforces this.
  CurrentOrderIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentOrderIdProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$currentOrderIdHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currentOrderId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currentOrderIdHash() => r'1ed5a8b66b28140b770e0d149ede87f24e1b6d5e';
