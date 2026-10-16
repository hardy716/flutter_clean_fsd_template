/// A delivery destination. Value type — no behavior, no I/O.
class ShippingAddress {
  const ShippingAddress({
    required this.id,
    required this.recipient,
    required this.line1,
    required this.postalCode,
  });

  final String id;
  final String recipient;
  final String line1;
  final String postalCode;

  @override
  bool operator ==(Object other) =>
      other is ShippingAddress &&
      other.id == id &&
      other.recipient == recipient &&
      other.line1 == line1 &&
      other.postalCode == postalCode;

  @override
  int get hashCode => Object.hash(id, recipient, line1, postalCode);
}
