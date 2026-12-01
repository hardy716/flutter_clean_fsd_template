import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/network/dio_client.dart';
import '../domain/entities/counter.dart';
import '../domain/entities/counter_action.dart';

part 'counter_repository.g.dart';

/// `keepAlive` because this reference app keeps the counter's value in the
/// repository instead of a backend: an autoDispose repository would reset the
/// count every time the counter screen was left.
@Riverpod(keepAlive: true)
CounterRepository counterRepository(Ref ref) =>
    CounterRepository(ref.watch(dioClientProvider));

/// The only thing in the app that may hold a [Dio].
///
/// The transport seam is wired but deliberately unexercised, so the app runs
/// with no server. Each method carries the request a real implementation would
/// send, and the artificial delays stand in for its latency.
class CounterRepository {
  CounterRepository(this._dio);

  // Held to prove the seam is real and to keep this file the single place a
  // transport type appears. See the commented request in each method.
  // ignore: unused_field
  final Dio _dio;

  int _value = 0;

  Future<Counter> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // final response = await _dio.get<Map<String, dynamic>>('/counter');
    // return Counter.fromJson(response.data!);
    return Counter(
      value: _value,
      lastAction: 'initialized',
      lastUpdated: DateTime.now(),
    );
  }

  Future<Counter> apply(CounterAction action) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // final response = await _dio.post<Map<String, dynamic>>(
    //   '/counter',
    //   data: {'action': action.name},
    // );
    // return Counter.fromJson(response.data!);
    switch (action) {
      case CounterAction.increment:
        _value++;
      case CounterAction.decrement:
        _value--;
      case CounterAction.reset:
        _value = 0;
    }

    return Counter(
      value: _value,
      lastAction: action.name,
      lastUpdated: DateTime.now(),
    );
  }
}
