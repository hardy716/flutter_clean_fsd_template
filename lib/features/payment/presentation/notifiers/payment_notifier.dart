import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/payment_repository.dart';
import '../../domain/entities/payment_method.dart';

part 'payment_notifier.g.dart';

@riverpod
class PaymentNotifier extends _$PaymentNotifier {
  @override
  Future<PaymentMethod?> build() {
    return ref.watch(paymentRepositoryProvider).defaultMethod();
  }
}

/// Same `hasValue` reasoning as `isShippingValidProvider`.
@riverpod
bool isPaymentMethodValid(Ref ref) {
  final state = ref.watch(paymentNotifierProvider);
  return state.hasValue && state.value != null;
}
