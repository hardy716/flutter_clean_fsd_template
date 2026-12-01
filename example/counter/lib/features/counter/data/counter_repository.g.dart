// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'counter_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `keepAlive` because this reference app keeps the counter's value in the
/// repository instead of a backend: an autoDispose repository would reset the
/// count every time the counter screen was left.

@ProviderFor(counterRepository)
final counterRepositoryProvider = CounterRepositoryProvider._();

/// `keepAlive` because this reference app keeps the counter's value in the
/// repository instead of a backend: an autoDispose repository would reset the
/// count every time the counter screen was left.

final class CounterRepositoryProvider
    extends
        $FunctionalProvider<
          CounterRepository,
          CounterRepository,
          CounterRepository
        >
    with $Provider<CounterRepository> {
  /// `keepAlive` because this reference app keeps the counter's value in the
  /// repository instead of a backend: an autoDispose repository would reset the
  /// count every time the counter screen was left.
  CounterRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'counterRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$counterRepositoryHash();

  @$internal
  @override
  $ProviderElement<CounterRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CounterRepository create(Ref ref) {
    return counterRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CounterRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CounterRepository>(value),
    );
  }
}

String _$counterRepositoryHash() => r'e9fae954dd8b7f07cf2f15a8e9faafe250ee83cd';
