import '../../domain/models/order_model.dart';
import '../repositories/orders_repository.dart';

/// Business helpers for filtering/sorting orders (UI-level).
class OrdersService {
  OrdersService(this._repo);

  final OrdersRepository _repo;

  Future<List<OrderModel>> listOrders({
    String? query,
    String? status,
    String? paymentStatus,
    String sortBy = 'newest',
  }) async {
    final list = await _repo.listOrders(
      query: query,
      status: status,
      paymentStatus: paymentStatus,
    );
    return _sort(list, sortBy);
  }

  Future<OrderModel?> getOrderById(String id) => _repo.getById(id);

  Future<OrderModel> createOrder(OrderModel draft) => _repo.createOrder(draft);

  Future<OrderModel> updateOrder(OrderModel updated) => _repo.updateOrder(updated);

  List<OrderModel> _sort(List<OrderModel> list, String sortBy) {
    switch (sortBy) {
      case 'due_soon':
        list = List.from(list)
          ..sort((a, b) {
            final aDue = a.dueDate ?? DateTime(9999);
            final bDue = b.dueDate ?? DateTime(9999);
            return aDue.compareTo(bDue);
          });
        break;
      case 'highest_amount':
        list = List.from(list)
          ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
        break;
      case 'newest':
      default:
        list = List.from(list)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return list;
  }
}
