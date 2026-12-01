// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_session_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens and closes a counter session.
///
/// This is the one feature-to-feature edge in the app: it imports
/// `features/counter/counter.dart` — the **barrel**, never a path inside it —
/// because warming the counter is part of starting a session. One
/// unidirectional edge is legal under the dependency rule; the edge back from
/// `counter` to here does not exist, so the feature graph stays acyclic and
/// the architecture test passes.
///
/// `keepAlive` because [start] outlives the widget that triggers it: the
/// button is gone from the tree (status becomes `started`, which renders
/// nothing) long before the awaits finish, and an autoDispose notifier would
/// be collected mid-flight.

@ProviderFor(CounterSessionNotifier)
final counterSessionNotifierProvider = CounterSessionNotifierProvider._();

/// Opens and closes a counter session.
///
/// This is the one feature-to-feature edge in the app: it imports
/// `features/counter/counter.dart` — the **barrel**, never a path inside it —
/// because warming the counter is part of starting a session. One
/// unidirectional edge is legal under the dependency rule; the edge back from
/// `counter` to here does not exist, so the feature graph stays acyclic and
/// the architecture test passes.
///
/// `keepAlive` because [start] outlives the widget that triggers it: the
/// button is gone from the tree (status becomes `started`, which renders
/// nothing) long before the awaits finish, and an autoDispose notifier would
/// be collected mid-flight.
final class CounterSessionNotifierProvider
    extends $NotifierProvider<CounterSessionNotifier, void> {
  /// Opens and closes a counter session.
  ///
  /// This is the one feature-to-feature edge in the app: it imports
  /// `features/counter/counter.dart` — the **barrel**, never a path inside it —
  /// because warming the counter is part of starting a session. One
  /// unidirectional edge is legal under the dependency rule; the edge back from
  /// `counter` to here does not exist, so the feature graph stays acyclic and
  /// the architecture test passes.
  ///
  /// `keepAlive` because [start] outlives the widget that triggers it: the
  /// button is gone from the tree (status becomes `started`, which renders
  /// nothing) long before the awaits finish, and an autoDispose notifier would
  /// be collected mid-flight.
  CounterSessionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'counterSessionNotifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$counterSessionNotifierHash();

  @$internal
  @override
  CounterSessionNotifier create() => CounterSessionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$counterSessionNotifierHash() =>
    r'3a3cbf709b972f400d01a02f7639ca7211bf87be';

/// Opens and closes a counter session.
///
/// This is the one feature-to-feature edge in the app: it imports
/// `features/counter/counter.dart` — the **barrel**, never a path inside it —
/// because warming the counter is part of starting a session. One
/// unidirectional edge is legal under the dependency rule; the edge back from
/// `counter` to here does not exist, so the feature graph stays acyclic and
/// the architecture test passes.
///
/// `keepAlive` because [start] outlives the widget that triggers it: the
/// button is gone from the tree (status becomes `started`, which renders
/// nothing) long before the awaits finish, and an autoDispose notifier would
/// be collected mid-flight.

abstract class _$CounterSessionNotifier extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
