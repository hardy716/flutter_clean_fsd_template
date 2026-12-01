/// Everything needed to place one order. Value type — no behaviour, no I/O,
/// and no knowledge of the wire format (the repository maps that).
class OrderRequest {
  const OrderRequest({
    required this.orderId,
    required this.addressId,
    required this.paymentMethodId,
  });

  final String orderId;
  final String addressId;
  final String paymentMethodId;

  @override
  bool operator ==(Object other) =>
      other is OrderRequest &&
      other.orderId == orderId &&
      other.addressId == addressId &&
      other.paymentMethodId == paymentMethodId;

  @override
  int get hashCode => Object.hash(orderId, addressId, paymentMethodId);
}
