import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../features/payment/payment.dart';
import '../../../features/shipping/shipping.dart';

part 'order_submission.g.dart';

/// Whether the submit button should be enabled.
///
/// This is a **UI affordance**, which is why it lives with the page that draws
/// the button rather than in `features/order/`. The business precondition is a
/// different thing and lives inside `submitOrderAction`, checked against the
/// values themselves — see the note there on why the two are not merged.
///
/// It reads only the two features' read-only validity projections, so it is
/// not itself scoped and does not declare `dependencies: [currentOrderId]`.
/// `riverpod_lint`'s `provider_dependencies` flags a declared-but-unused
/// dependency, which is how that was caught.
@riverpod
bool canSubmitOrder(Ref ref) {
  return ref.watch(isShippingValidProvider) &&
      ref.watch(isPaymentMethodValidProvider);
}
