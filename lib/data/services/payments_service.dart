import '../../domain/models/payment_model.dart';
import '../repositories/payments_repository.dart';

/// Business rules: validate payment, prevent overpayment, prepare computed totals/status.
class PaymentsService {
  PaymentsService(this._repo);

  final PaymentsRepository _repo;

  Future<List<PaymentModel>> listPayments(String orderId) {
    return _repo.listPayments(orderId);
  }

  /// Validates amount > 0 and prevents overpayment. Throws on error.
  Future<void> addPayment({
    required String orderId,
    required PaymentModel payment,
    required num orderTotalAmount,
    required num currentPaidAmount,
    required num currentBalance,
  }) async {
    if (payment.amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    final maxAllowed = orderTotalAmount - currentPaidAmount;
    if (payment.amount > maxAllowed) {
      final maxStr = maxAllowed is double
          ? maxAllowed.toStringAsFixed(2)
          : maxAllowed.toString();
      throw StateError('Overpayment not allowed. Maximum you can record is $maxStr');
    }
    await _repo.addPayment(
      orderId: orderId,
      payment: payment,
      orderTotalAmount: orderTotalAmount,
      currentPaidAmount: currentPaidAmount,
      currentBalance: currentBalance,
    );
  }

  /// Helper: compute new payment status from amounts (for UI display).
  static String computedPaymentStatus(num total, num paid) {
    if (paid <= 0) return 'unpaid';
    if (paid >= total) return 'paid';
    return 'partial';
  }
}
