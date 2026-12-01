import 'package:freezed_annotation/freezed_annotation.dart';

part 'counter_status.freezed.dart';

/// Whether the counter session is running.
///
/// This belongs to the session slice, not to the counter: the counter does not
/// care whether a session is open, while the session is the thing that opens
/// and closes one. Putting it here keeps the dependency pointing one way,
/// `counter_session -> counter`, with nothing pointing back.
@freezed
sealed class CounterStatus with _$CounterStatus {
  const factory CounterStatus.stopped() = CounterStopped;
  const factory CounterStatus.starting() = CounterStarting;
  const factory CounterStatus.started() = CounterStarted;
  const factory CounterStatus.error(String message) = CounterStatusError;
}
