// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's single HTTP client.
///
/// `keepAlive` because a client owns a connection pool: rebuilding it per
/// listener would discard live sockets. Disposal is explicit via
/// [Ref.onDispose], so the pool closes when the container does.
///
/// Transport types stay behind this seam. Only `features/*/data/` and
/// `shared/network/` may import this file — the architecture test enforces it.

@ProviderFor(dioClient)
final dioClientProvider = DioClientProvider._();

/// The app's single HTTP client.
///
/// `keepAlive` because a client owns a connection pool: rebuilding it per
/// listener would discard live sockets. Disposal is explicit via
/// [Ref.onDispose], so the pool closes when the container does.
///
/// Transport types stay behind this seam. Only `features/*/data/` and
/// `shared/network/` may import this file — the architecture test enforces it.

final class DioClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The app's single HTTP client.
  ///
  /// `keepAlive` because a client owns a connection pool: rebuilding it per
  /// listener would discard live sockets. Disposal is explicit via
  /// [Ref.onDispose], so the pool closes when the container does.
  ///
  /// Transport types stay behind this seam. Only `features/*/data/` and
  /// `shared/network/` may import this file — the architecture test enforces it.
  DioClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dioClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioClientHash() => r'a33979073fed35521128aec39694036a37f9e72a';
