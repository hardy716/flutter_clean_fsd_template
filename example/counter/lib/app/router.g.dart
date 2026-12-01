// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Binds route names from [AppRoutes] to page widgets, and keeps the location
/// in step with the session status.
///
/// This is the only file that knows both a route name and a page widget. It
/// reads `counter_session` through that slice's barrel, which is an `app/` to
/// `features/` dependency — allowed, and the reverse never happens.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Binds route names from [AppRoutes] to page widgets, and keeps the location
/// in step with the session status.
///
/// This is the only file that knows both a route name and a page widget. It
/// reads `counter_session` through that slice's barrel, which is an `app/` to
/// `features/` dependency — allowed, and the reverse never happens.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Binds route names from [AppRoutes] to page widgets, and keeps the location
  /// in step with the session status.
  ///
  /// This is the only file that knows both a route name and a page widget. It
  /// reads `counter_session` through that slice's barrel, which is an `app/` to
  /// `features/` dependency — allowed, and the reverse never happens.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'6a3777f6fc9a59c194f33bfea2d2201fd2066346';
