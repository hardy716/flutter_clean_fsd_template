import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_client.g.dart';

/// The app's single HTTP client.
///
/// `keepAlive` because a client owns a connection pool: rebuilding it per
/// listener would discard live sockets. Disposal is explicit via
/// [Ref.onDispose], so the pool closes when the container does.
///
/// Transport types stay behind this seam. Only `features/*/data/` and
/// `shared/network/` may import this file — the architecture test enforces it.
@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final dio = Dio()
    ..options.baseUrl = 'https://jsonplaceholder.typicode.com'
    ..options.connectTimeout = const Duration(seconds: 5)
    ..options.receiveTimeout = const Duration(seconds: 3)
    ..interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );

  ref.onDispose(dio.close);
  return dio;
}
