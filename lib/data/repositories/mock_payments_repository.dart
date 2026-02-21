import '../../core/utils/app_error.dart';
import '../../domain/models/payment_model.dart';
import 'orders_repository.dart';
import 'payments_repository.dart';

/// In-memory payments. Simulates atomic order update with payment.
/// TODO: Firestore — replace with transaction (payments subcollection + order update).
class MockPaymentsRepository implements PaymentsRepository {
  MockPaymentsRepository(this._ordersRepo);

  final OrdersRepository _ordersRepo;
  final Map<String, List<PaymentModel>> _byOrderId = {};
  int _paymentIdCounter = 1;

  @override
  Future<List<PaymentModel>> listPayments(String orderId) async {
    final list = _byOrderId[orderId];
    if (list == null) return [];
    return List.from(list)..sort((a, b) => b.paidAt.compareTo(a.paidAt));
  }

  @override
  Future<void> addPayment({
    required String orderId,
    required PaymentModel payment,
    required num orderTotalAmount,
    required num currentPaidAmount,
    required num currentBalance,
  }) async {
    if (payment.amount <= 0) {
      throw const AppError(
        code: 'invalid',
        message: 'Payment amount must be greater than 0.',
      );
    }
    final newPaid = currentPaidAmount + payment.amount;
    if (newPaid > orderTotalAmount) {
      throw const AppError(
        code: 'overpay',
        message: 'Payment exceeds remaining balance.',
      );
    }
    final newBalance = (orderTotalAmount - newPaid).clamp(0.0, double.infinity);
    String newPaymentStatus;
    if (newPaid <= 0) {
      newPaymentStatus = 'unpaid';
    } else if (newPaid >= orderTotalAmount) {
      newPaymentStatus = 'paid';
    } else {
      newPaymentStatus = 'partial';
    }
    final updatedAt = DateTime.now();
    final paymentWithId = PaymentModel(
      id: payment.id.isEmpty ? 'pay-mock-$_paymentIdCounter' : payment.id,
      orderId: payment.orderId,
      amount: payment.amount,
      method: payment.method,
      paidAt: payment.paidAt,
      recordedByUid: payment.recordedByUid,
      note: payment.note,
    );
    if (payment.id.isEmpty) _paymentIdCounter++;
    _byOrderId.putIfAbsent(orderId, () => []).add(paymentWithId);
    await _ordersRepo.applyPaymentUpdate(
      orderId: orderId,
      newPaidAmount: newPaid,
      newBalance: newBalance,
      newPaymentStatus: newPaymentStatus,
      updatedAt: updatedAt,
    );
  }
}
