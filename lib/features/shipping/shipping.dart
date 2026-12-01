/// Public API of the shipping feature.
///
/// `shippingNotifierProvider` is intentionally NOT exported. Exporting it with
/// `show` would still hand callers `.notifier` and every mutating method —
/// `show` restricts names, not capabilities. Outside layers get a read-only
/// projection and an intent-named action instead.
library;

export 'domain/entities/shipping_address.dart';
export 'presentation/notifiers/shipping_notifier.dart'
    show
        shippingAddressProvider,
        isShippingValidProvider,
        saveShippingAddressMutation;
export 'presentation/widgets/shipping_address_section.dart';
