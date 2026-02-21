import '../../domain/models/order_model.dart';
import 'orders_repository.dart';

/// In-memory orders for Phase 0/1 UI.
class MockOrdersRepository implements OrdersRepository {
  MockOrdersRepository() {
    _orders.addAll(_seedOrders);
  }

  final List<OrderModel> _orders = [];
  int _idCounter = 100;

  static List<OrderModel> get _seedOrders {
    final now = DateTime.now();
    return [
      OrderModel(
        id: '1',
        branchId: 'branch-main',
        createdByUid: 'user-1',
        customerName: 'Juan Dela Cruz',
        contact: '09171234567',
        productType: 'Tarpaulin',
        quantity: 2,
        totalAmount: 1500,
        paidAmount: 500,
        balance: 1000,
        paymentStatus: PaymentStatus.partial,
        status: OrderStatus.printing,
        dueDate: now.add(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
        imageUrls: ['https://picsum.photos/200/200?random=1'],
      ),
      OrderModel(
        id: '2',
        branchId: 'branch-main',
        createdByUid: 'user-1',
        customerName: 'Maria Santos',
        productType: 'Stickers',
        quantity: 100,
        totalAmount: 800,
        paidAmount: 800,
        balance: 0,
        paymentStatus: PaymentStatus.paid,
        status: OrderStatus.released,
        dueDate: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now,
        imageUrls: [],
      ),
      OrderModel(
        id: '3',
        branchId: 'branch-main',
        createdByUid: 'user-1',
        customerName: 'Pedro Reyes',
        contact: '09187654321',
        productType: 'Business Cards',
        quantity: 500,
        totalAmount: 2500,
        paidAmount: 0,
        balance: 2500,
        paymentStatus: PaymentStatus.unpaid,
        status: OrderStatus.newOrder,
        dueDate: now.add(const Duration(days: 5)),
        createdAt: now,
        updatedAt: now,
        imageUrls: ['https://picsum.photos/200/200?random=2', 'https://picsum.photos/200/200?random=3'],
      ),
    ];
  }

  @override
  Future<List<OrderModel>> listOrders({
    String? query,
    String? status,
    String? paymentStatus,
  }) async {
    var list = List<OrderModel>.from(_orders);
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list.where((o) {
        return o.customerName.toLowerCase().contains(q) ||
            o.productType.toLowerCase().contains(q);
      }).toList();
    }
    if (status != null && status.isNotEmpty) {
      final s = _parseOrderStatus(status);
      if (s != null) list = list.where((o) => o.status == s).toList();
    }
    if (paymentStatus != null && paymentStatus.isNotEmpty) {
      final p = _parsePaymentStatus(paymentStatus);
      if (p != null) list = list.where((o) => o.paymentStatus == p).toList();
    }
    return list;
  }

  OrderStatus? _parseOrderStatus(String v) {
    switch (v.toLowerCase()) {
      case 'new':
        return OrderStatus.newOrder;
      case 'printing':
        return OrderStatus.printing;
      case 'ready':
        return OrderStatus.ready;
      case 'released':
        return OrderStatus.released;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return null;
    }
  }

  PaymentStatus? _parsePaymentStatus(String v) {
    switch (v.toLowerCase()) {
      case 'unpaid':
        return PaymentStatus.unpaid;
      case 'partial':
        return PaymentStatus.partial;
      case 'paid':
        return PaymentStatus.paid;
      default:
        return null;
    }
  }

  @override
  Future<OrderModel> createOrder(OrderModel draft) async {
    _idCounter++;
    final created = draft.copyWith(
      id: 'mock-$_idCounter',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _orders.insert(0, created);
    return created;
  }

  @override
  Future<OrderModel> updateOrder(OrderModel updated) async {
    final i = _orders.indexWhere((o) => o.id == updated.id);
    if (i < 0) throw StateError('Order not found: ${updated.id}');
    final withUpdated = updated.copyWith(updatedAt: DateTime.now());
    _orders[i] = withUpdated;
    return withUpdated;
  }

  @override
  Future<OrderModel?> getById(String id) async {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<OrderModel> applyPaymentUpdate({
    required String orderId,
    required num newPaidAmount,
    required num newBalance,
    required String newPaymentStatus,
    required DateTime updatedAt,
  }) async {
    final i = _orders.indexWhere((o) => o.id == orderId);
    if (i < 0) throw StateError('Order not found: $orderId');
    final order = _orders[i];
    final status = _parsePaymentStatus(newPaymentStatus) ?? order.paymentStatus;
    final updated = order.copyWith(
      paidAmount: newPaidAmount.toDouble(),
      balance: newBalance.toDouble(),
      paymentStatus: status,
      updatedAt: updatedAt,
    );
    _orders[i] = updated;
    return updated;
  }
}
