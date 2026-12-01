// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_status_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the session status. The router redirects off it, the start button
/// renders off it, and `CounterSessionNotifier` is what moves it.
///
/// `keepAlive` for two reasons, and the second one is not optional. Session
/// status is app-scoped: the router subscribes for the whole run, so there is
/// no point at which dropping it would be correct. And `CounterSessionNotifier`
/// is itself `keepAlive`, so `riverpod_lint`'s
/// `only_use_keep_alive_inside_keep_alive` rejects an autoDispose status here —
/// a diagnostic that cannot be silenced with `// ignore:`, because it is an
/// `analysis_server_plugin` warning rather than a core-analyzer lint.

@ProviderFor(CounterStatusNotifier)
final counterStatusNotifierProvider = CounterStatusNotifierProvider._();

/// Holds the session status. The router redirects off it, the start button
/// renders off it, and `CounterSessionNotifier` is what moves it.
///
/// `keepAlive` for two reasons, and the second one is not optional. Session
/// status is app-scoped: the router subscribes for the whole run, so there is
/// no point at which dropping it would be correct. And `CounterSessionNotifier`
/// is itself `keepAlive`, so `riverpod_lint`'s
/// `only_use_keep_alive_inside_keep_alive` rejects an autoDispose status here —
/// a diagnostic that cannot be silenced with `// ignore:`, because it is an
/// `analysis_server_plugin` warning rather than a core-analyzer lint.
final class CounterStatusNotifierProvider
    extends $NotifierProvider<CounterStatusNotifier, CounterStatus> {
  /// Holds the session status. The router redirects off it, the start button
  /// renders off it, and `CounterSessionNotifier` is what moves it.
  ///
  /// `keepAlive` for two reasons, and the second one is not optional. Session
  /// status is app-scoped: the router subscribes for the whole run, so there is
  /// no point at which dropping it would be correct. And `CounterSessionNotifier`
  /// is itself `keepAlive`, so `riverpod_lint`'s
  /// `only_use_keep_alive_inside_keep_alive` rejects an autoDispose status here —
  /// a diagnostic that cannot be silenced with `// ignore:`, because it is an
  /// `analysis_server_plugin` warning rather than a core-analyzer lint.
  CounterStatusNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'counterStatusNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$counterStatusNotifierHash();

  @$internal
  @override
  CounterStatusNotifier create() => CounterStatusNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CounterStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CounterStatus>(value),
    );
  }
}

String _$counterStatusNotifierHash() =>
    r'671b4c70c50c7c6546d780699d5dbb49fc94c91d';

/// Holds the session status. The router redirects off it, the start button
/// renders off it, and `CounterSessionNotifier` is what moves it.
///
/// `keepAlive` for two reasons, and the second one is not optional. Session
/// status is app-scoped: the router subscribes for the whole run, so there is
/// no point at which dropping it would be correct. And `CounterSessionNotifier`
/// is itself `keepAlive`, so `riverpod_lint`'s
/// `only_use_keep_alive_inside_keep_alive` rejects an autoDispose status here —
/// a diagnostic that cannot be silenced with `// ignore:`, because it is an
/// `analysis_server_plugin` warning rather than a core-analyzer lint.

abstract class _$CounterStatusNotifier extends $Notifier<CounterStatus> {
  CounterStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CounterStatus, CounterStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CounterStatus, CounterStatus>,
              CounterStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
