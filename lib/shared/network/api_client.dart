import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

/// Thrown by [ApiClient] for any transport-level failure.
///
/// `data/` layers catch this and map it to a domain failure. Nothing above
/// `data/` may catch or reference it — enforced by
/// `test/architecture/dependency_rule_test.dart`.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// The transport seam, backed by an in-memory store.
///
/// It is a **working fake**, not a stub that throws. That matters: with a
/// throwing transport every notifier in this template settled into its error
/// state, so the reference slice could only ever render
/// "Could not load the default address" and a permanently disabled submit
/// button. Nothing the standard documents was observable by running it.
///
/// Unknown paths still throw [ApiException], so the error path stays reachable
/// — `test/features/shipping/shipping_notifier_test.dart` drives it.
///
/// Swapping in a real client means replacing this class body with `package:http`
/// or `dio` and keeping the two method signatures. No layer above `data/` sees
/// the difference, which is the point of the seam.
class ApiClient {
  ApiClient([this._latency = const Duration(milliseconds: 120)])
    : _store = {
        '/shipping/default': {
          'id': 'addr-1',
          'recipient': 'Hardy',
          'line1': '12 Sejong-daero, Jung-gu, Seoul',
          'postal_code': '04524',
        },
        '/payment/default': {'id': 'card-1', 'label': 'Visa ···· 4242'},
      };

  /// A client with an empty store: every read 404s. This is how the
  /// transport-failure path is driven from a test — see
  /// `test/features/shipping/shipping_notifier_test.dart`.
  ApiClient.empty([this._latency = Duration.zero]) : _store = {};

  final Duration _latency;
  final Map<String, Map<String, Object?>> _store;

  /// Paths that accept a write even when nothing is stored there yet.
  static const _writable = {'/shipping/default', '/orders'};

  Future<Map<String, Object?>> getJson(String path) async {
    await Future<void>.delayed(_latency);
    final row = _store[path];
    if (row == null) {
      throw ApiException('No resource at $path', statusCode: 404);
    }
    return Map<String, Object?>.of(row);
  }

  Future<void> postJson(String path, Map<String, Object?> body) async {
    await Future<void>.delayed(_latency);
    if (!_writable.contains(path)) {
      throw ApiException('$path is not writable', statusCode: 405);
    }
    _store[path] = Map<String, Object?>.of(body);
  }
}

/// One client for the whole app.
///
/// `keepAlive` because the fake's `_store` **is** the backing data: an
/// autoDispose client would forget every write the moment no listener held it,
/// and a real client would discard its connection pool for the same reason.
@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient();
