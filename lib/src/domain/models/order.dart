import 'payment.dart';

enum OrderStatus {
  newOrder,
  inProduction,
  ready,
  released,
  cancelled,
}

enum PaymentState {
  unpaid,
  partial,
  paid,
}

class Order {
  const Order({
    required this.id,
    required this.branchId,
    required this.createdAt,
    required this.walkIn,
    required this.customerName,
    required this.contact,
    required this.productType,
    required this.quantity,
    required this.totalAmount,
    required this.status,
    required this.dueDate,
    required this.notes,
    required this.payments,
  });

  final String id;
  final String branchId;
  final DateTime createdAt;

  final bool walkIn;
  final String? customerName;
  final String? contact;

  final String productType;
  final int? quantity;

  final double totalAmount;
  final OrderStatus status;
  final DateTime? dueDate;
  final String? notes;

  final List<Payment> payments;

  double get totalPaid => payments.fold<double>(0, (sum, p) => sum + p.amount);

  double get balance =>
      (totalAmount - totalPaid).clamp(0, double.infinity).toDouble();

  PaymentState get paymentState {
    if (totalPaid <= 0) return PaymentState.unpaid;
    if (totalPaid + 0.0001 < totalAmount) return PaymentState.partial;
    return PaymentState.paid;
  }

  String get statusLabel => switch (status) {
        OrderStatus.newOrder => 'New',
        OrderStatus.inProduction => 'In Production',
        OrderStatus.ready => 'Ready',
        OrderStatus.released => 'Released',
        OrderStatus.cancelled => 'Cancelled',
      };

  String get paymentStateLabel => switch (paymentState) {
        PaymentState.unpaid => 'Unpaid',
        PaymentState.partial => 'Partial',
        PaymentState.paid => 'Paid',
      };

  Order copyWith({
    OrderStatus? status,
    List<Payment>? payments,
  }) {
    return Order(
      id: id,
      branchId: branchId,
      createdAt: createdAt,
      walkIn: walkIn,
      customerName: customerName,
      contact: contact,
      productType: productType,
      quantity: quantity,
      totalAmount: totalAmount,
      status: status ?? this.status,
      dueDate: dueDate,
      notes: notes,
      payments: payments ?? this.payments,
    );
  }
}

