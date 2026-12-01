import 'package:freezed_annotation/freezed_annotation.dart';

part 'counter.freezed.dart';
part 'counter.g.dart';

/// The counter as the server reports it. Value type — no behaviour, no I/O.
@freezed
abstract class Counter with _$Counter {
  const factory Counter({
    @Default(0) int value,
    @Default('') String lastAction,
    DateTime? lastUpdated,
  }) = _Counter;

  factory Counter.fromJson(Map<String, dynamic> json) =>
      _$CounterFromJson(json);
}

extension CounterX on Counter {
  bool get isPositive => value > 0;
  bool get isNegative => value < 0;
  bool get isZero => value == 0;

  /// The line under the number.
  String get displayText {
    if (isZero) return 'Zero';
    if (isPositive) return 'Positive! 😊';
    return 'Negative 🤔';
  }
}
