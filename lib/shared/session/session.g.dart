// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// KEEPALIVE JUSTIFICATION: identity must survive every navigation. Letting
/// this auto-dispose would re-authenticate on each route change.
///
/// Note that `keepAlive` is NOT Riverpod's default: hand-written providers
/// default to `isAutoDispose = false`
/// (riverpod-3.2.1/lib/src/providers/provider.dart:24), while `@riverpod`
/// codegen emits `isAutoDispose: !keepAlive` with `keepAlive = false`
/// (riverpod_annotation-4.0.2/lib/src/riverpod_annotation.dart:24,
/// riverpod_generator-4.0.3/lib/src/templates/provider.dart:113). So under
/// this standard everything auto-disposes unless annotated like this.

@ProviderFor(session)
final sessionProvider = SessionProvider._();

/// KEEPALIVE JUSTIFICATION: identity must survive every navigation. Letting
/// this auto-dispose would re-authenticate on each route change.
///
/// Note that `keepAlive` is NOT Riverpod's default: hand-written providers
/// default to `isAutoDispose = false`
/// (riverpod-3.2.1/lib/src/providers/provider.dart:24), while `@riverpod`
/// codegen emits `isAutoDispose: !keepAlive` with `keepAlive = false`
/// (riverpod_annotation-4.0.2/lib/src/riverpod_annotation.dart:24,
/// riverpod_generator-4.0.3/lib/src/templates/provider.dart:113). So under
/// this standard everything auto-disposes unless annotated like this.

final class SessionProvider
    extends $FunctionalProvider<Session, Session, Session>
    with $Provider<Session> {
  /// KEEPALIVE JUSTIFICATION: identity must survive every navigation. Letting
  /// this auto-dispose would re-authenticate on each route change.
  ///
  /// Note that `keepAlive` is NOT Riverpod's default: hand-written providers
  /// default to `isAutoDispose = false`
  /// (riverpod-3.2.1/lib/src/providers/provider.dart:24), while `@riverpod`
  /// codegen emits `isAutoDispose: !keepAlive` with `keepAlive = false`
  /// (riverpod_annotation-4.0.2/lib/src/riverpod_annotation.dart:24,
  /// riverpod_generator-4.0.3/lib/src/templates/provider.dart:113). So under
  /// this standard everything auto-disposes unless annotated like this.
  SessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionHash();

  @$internal
  @override
  $ProviderElement<Session> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Session create(Ref ref) {
    return session(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Session value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Session>(value),
    );
  }
}

String _$sessionHash() => r'b89902255b6cf1ad7dff95dfde0d6232f2fa3f96';
