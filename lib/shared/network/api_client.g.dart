// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One client for the whole app.
///
/// `keepAlive` because the fake's `_store` **is** the backing data: an
/// autoDispose client would forget every write the moment no listener held it,
/// and a real client would discard its connection pool for the same reason.

@ProviderFor(apiClient)
final apiClientProvider = ApiClientProvider._();

/// One client for the whole app.
///
/// `keepAlive` because the fake's `_store` **is** the backing data: an
/// autoDispose client would forget every write the moment no listener held it,
/// and a real client would discard its connection pool for the same reason.

final class ApiClientProvider
    extends $FunctionalProvider<ApiClient, ApiClient, ApiClient>
    with $Provider<ApiClient> {
  /// One client for the whole app.
  ///
  /// `keepAlive` because the fake's `_store` **is** the backing data: an
  /// autoDispose client would forget every write the moment no listener held it,
  /// and a real client would discard its connection pool for the same reason.
  ApiClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'apiClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$apiClientHash();

  @$internal
  @override
  $ProviderElement<ApiClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ApiClient create(Ref ref) {
    return apiClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApiClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApiClient>(value),
    );
  }
}

String _$apiClientHash() => r'90c807f03b90249684265cc91739139c2c89eeb9';
