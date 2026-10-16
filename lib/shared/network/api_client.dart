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

/// Minimal transport seam. A real project swaps the body for `package:http`
/// or `dio`; the template keeps it dependency-free so the template itself
/// has nothing to mock.
class ApiClient {
  const ApiClient();

  Future<Map<String, Object?>> getJson(String path) async {
    throw const ApiException(
      'ApiClient.getJson is not implemented in the template',
    );
  }

  Future<void> postJson(String path, Map<String, Object?> body) async {
    throw const ApiException(
      'ApiClient.postJson is not implemented in the template',
    );
  }
}
