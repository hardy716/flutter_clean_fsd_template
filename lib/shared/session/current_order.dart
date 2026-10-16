import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'current_order.g.dart';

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
@Riverpod(dependencies: [])
String currentOrderId(Ref ref) =>
    throw UnimplementedError('currentOrderIdProvider must be scoped per route');
