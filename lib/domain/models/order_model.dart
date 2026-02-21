/// Order status (aligned with schema; UI-only for Phase 1).
enum OrderStatus {
  newOrder,
  printing,
  ready,
  released,
  cancelled,
}

/// Payment status (aligned with schema).
enum PaymentStatus {
  unpaid,
  partial,
  paid,
}

/// Order domain model. Fields match Firestore schema; imageUrls mock-only for Phase 1.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.branchId,
    required this.createdByUid,
    required this.customerName,
    this.contact,
    required this.productType,
    this.quantity,
    required this.totalAmount,
    this.paidAmount = 0,
    required this.balance,
    required this.paymentStatus,
    required this.status,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrls = const [],
  });

  final String id;
  final String branchId;
  final String createdByUid;
  final String customerName;
  final String? contact;
  final String productType;
  final int? quantity;
  final double totalAmount;
  final double paidAmount;
  final double balance;
  final PaymentStatus paymentStatus;
  final OrderStatus status;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> imageUrls;

  OrderModel copyWith({
    String? id,
    String? branchId,
    String? createdByUid,
    String? customerName,
    String? contact,
    String? productType,
    int? quantity,
    double? totalAmount,
    double? paidAmount,
    double? balance,
    PaymentStatus? paymentStatus,
    OrderStatus? status,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? imageUrls,
  }) {
    return OrderModel(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      createdByUid: createdByUid ?? this.createdByUid,
      customerName: customerName ?? this.customerName,
      contact: contact ?? this.contact,
      productType: productType ?? this.productType,
      quantity: quantity ?? this.quantity,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      balance: balance ?? this.balance,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }

  static PaymentStatus paymentStatusFromAmount(double total, double paid) {
    if (paid <= 0) return PaymentStatus.unpaid;
    if (paid >= total) return PaymentStatus.paid;
    return PaymentStatus.partial;
  }

  static String orderStatusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.newOrder:
        return 'New';
      case OrderStatus.printing:
        return 'Printing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.released:
        return 'Released';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  static String paymentStatusLabel(PaymentStatus p) {
    switch (p) {
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.partial:
        return 'Partial';
      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}
