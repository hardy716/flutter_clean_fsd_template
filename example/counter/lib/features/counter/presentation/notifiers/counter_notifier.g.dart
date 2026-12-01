// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the counter screen's state and the three mutations that change it.
///
/// Reads and writes live together here on purpose. Canonical FSD split them —
/// the value in an `entities/counter` slice, the mutations in a
/// `features/counter-actions` slice — because an entity layer is read-only by
/// definition. Clean FSD has no entity layer, so a slice owns its whole
/// lifecycle and the split has nothing left to express.
///
/// autoDispose, deliberately: leaving the screen drops the state and returning
/// re-fetches, exactly as the canonical-FSD original behaves. The count itself
/// survives in [CounterRepository], which is `keepAlive`.

@ProviderFor(CounterNotifier)
final counterNotifierProvider = CounterNotifierProvider._();

/// Owns the counter screen's state and the three mutations that change it.
///
/// Reads and writes live together here on purpose. Canonical FSD split them —
/// the value in an `entities/counter` slice, the mutations in a
/// `features/counter-actions` slice — because an entity layer is read-only by
/// definition. Clean FSD has no entity layer, so a slice owns its whole
/// lifecycle and the split has nothing left to express.
///
/// autoDispose, deliberately: leaving the screen drops the state and returning
/// re-fetches, exactly as the canonical-FSD original behaves. The count itself
/// survives in [CounterRepository], which is `keepAlive`.
final class CounterNotifierProvider
    extends $NotifierProvider<CounterNotifier, CounterState> {
  /// Owns the counter screen's state and the three mutations that change it.
  ///
  /// Reads and writes live together here on purpose. Canonical FSD split them —
  /// the value in an `entities/counter` slice, the mutations in a
  /// `features/counter-actions` slice — because an entity layer is read-only by
  /// definition. Clean FSD has no entity layer, so a slice owns its whole
  /// lifecycle and the split has nothing left to express.
  ///
  /// autoDispose, deliberately: leaving the screen drops the state and returning
  /// re-fetches, exactly as the canonical-FSD original behaves. The count itself
  /// survives in [CounterRepository], which is `keepAlive`.
  CounterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'counterNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$counterNotifierHash();

  @$internal
  @override
  CounterNotifier create() => CounterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CounterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CounterState>(value),
    );
  }
}

String _$counterNotifierHash() => r'06868c6fab93f6a13246399f0dfcee737eacf8fc';

/// Owns the counter screen's state and the three mutations that change it.
///
/// Reads and writes live together here on purpose. Canonical FSD split them —
/// the value in an `entities/counter` slice, the mutations in a
/// `features/counter-actions` slice — because an entity layer is read-only by
/// definition. Clean FSD has no entity layer, so a slice owns its whole
/// lifecycle and the split has nothing left to express.
///
/// autoDispose, deliberately: leaving the screen drops the state and returning
/// re-fetches, exactly as the canonical-FSD original behaves. The count itself
/// survives in [CounterRepository], which is `keepAlive`.

abstract class _$CounterNotifier extends $Notifier<CounterState> {
  CounterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CounterState, CounterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CounterState, CounterState>,
              CounterState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
