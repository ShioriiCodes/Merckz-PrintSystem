import '../../domain/models/payment_model.dart';

/// Abstract payments repository.
/// TODO: Firestore — addPayment as transaction: create payment doc + update order totals.
abstract class PaymentsRepository {
  Future<List<PaymentModel>> listPayments(String orderId);

  /// Adds payment and updates order totals atomically. Throws on validation/overpay.
  Future<void> addPayment({
    required String orderId,
    required PaymentModel payment,
    required num orderTotalAmount,
    required num currentPaidAmount,
    required num currentBalance,
  });
}
