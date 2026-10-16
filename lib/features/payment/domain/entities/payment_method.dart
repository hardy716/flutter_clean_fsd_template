class PaymentMethod {
  const PaymentMethod({required this.id, required this.label});

  final String id;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is PaymentMethod && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}
