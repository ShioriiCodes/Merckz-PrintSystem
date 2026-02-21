import '../repositories/mock_orders_repository.dart';
import 'orders_service.dart';

/// Phase 1: in-memory service. Replace with DI/Firebase in Phase 2.
final OrdersService ordersService = OrdersService(MockOrdersRepository());
