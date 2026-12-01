import 'package:freezed_annotation/freezed_annotation.dart';

import 'counter.dart';

part 'counter_state.freezed.dart';

/// What the counter screen can be showing.
///
/// [CounterInitial] is the first load and [CounterLoading] is a mutation in
/// flight; they are distinct because the screen captions them differently
/// ("Initializing..." vs "Processing...").
@freezed
sealed class CounterState with _$CounterState {
  const factory CounterState.initial() = CounterInitial;
  const factory CounterState.loading() = CounterLoading;
  const factory CounterState.loaded(Counter counter) = CounterLoaded;
  const factory CounterState.error(String message) = CounterError;
}

extension CounterStateX on CounterState {
  /// True while a mutation is in flight, which is when the action buttons
  /// must be disabled.
  bool get isLoading => this is CounterLoading;
}
