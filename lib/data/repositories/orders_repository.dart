import '../../domain/models/order_model.dart';

/// Abstract orders repository (Firestore implementation in Phase 2).
abstract class OrdersRepository {
  Future<List<OrderModel>> listOrders({
    String? query,
    String? status,
    String? paymentStatus,
  });

  Future<OrderModel> createOrder(OrderModel draft);

  Future<OrderModel> updateOrder(OrderModel updated);

  Future<OrderModel?> getById(String id);

  /// Apply payment update atomically.
  /// TODO: Firestore — run inside transaction with payments subcollection write.
  Future<OrderModel> applyPaymentUpdate({
    required String orderId,
    required num newPaidAmount,
    required num newBalance,
    required String newPaymentStatus,
    required DateTime updatedAt,
  });
}
