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

/// The selected method, or null when there is nothing usable yet.
/// Same `hasValue` reasoning as `shippingAddressProvider`.
@riverpod
PaymentMethod? paymentMethod(Ref ref) {
  final state = ref.watch(paymentNotifierProvider);
  return state.hasValue ? state.value : null;
}

/// Whether the order may proceed on payment grounds.
@riverpod
bool isPaymentMethodValid(Ref ref) =>
    ref.watch(paymentMethodProvider) != null;
