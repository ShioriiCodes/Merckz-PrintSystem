import 'package:flutter/material.dart';
import '../../../core/utils/app_error.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/session.dart';
import '../../../core/utils/ui_feedback.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/order_model.dart';
import '../../../domain/models/payment_model.dart';
import '../../auth_gate.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

/// Add Payment form. On tablet opens as dialog; on phone as full screen.
class AddPaymentScreen extends StatefulWidget {
  const AddPaymentScreen({
    super.key,
    required this.orderId,
    required this.orderTotalAmount,
    required this.currentPaidAmount,
    required this.currentBalance,
    this.onPaymentRecorded,
    this.showAsDialog = false,
  });

  final String orderId;
  final num orderTotalAmount;
  final num currentPaidAmount;
  final num currentBalance;
  final VoidCallback? onPaymentRecorded;
  /// When true, build as Dialog (tablet). When false, build as full screen.
  final bool showAsDialog;

  @override
  State<AddPaymentScreen> createState() => _AddPaymentScreenState();
}

class _AddPaymentScreenState extends State<AddPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _paidAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? get _amount {
    final v = double.tryParse(_amountController.text.trim());
    return v;
  }

  Future<void> _submit() async {
    if (!Permissions.canCreatePayment(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _amount;
    if (amount == null || amount <= 0) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Enter a valid amount greater than 0', isError: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final payment = PaymentModel(
        id: '',
        orderId: widget.orderId,
        amount: amount,
        method: _method,
        paidAt: _paidAt,
        recordedByUid: AppAuthState.instance.email,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      await paymentsService.addPayment(
        orderId: widget.orderId,
        payment: payment,
        orderTotalAmount: widget.orderTotalAmount,
        currentPaidAmount: widget.currentPaidAmount,
        currentBalance: widget.currentBalance,
      );
      await auditLogsService.logPaymentCreated(
        orderId: widget.orderId,
        payment: payment,
        branchId: Session.branchId,
      );
      if (mounted) {
        UiFeedback.showAppSnackBar(context, 'Payment recorded');
        widget.onPaymentRecorded?.call();
        Navigator.of(context).pop(true);
      }
    } on AppError catch (e) {
      if (mounted) UiFeedback.showAppSnackBar(context, e.message, isError: true);
    } catch (e) {
      if (mounted) {
        UiFeedback.showAppSnackBar(
          context,
          AppError.fromException(e, 'Failed to record payment').message,
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxPayable = (widget.orderTotalAmount - widget.currentPaidAmount)
        .clamp(0.0, double.infinity);
    final content = Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Record Payment',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Balance: ${OrderModel.paymentStatusLabel(PaymentStatus.unpaid)} • Max: ₱${maxPayable.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _amountController,
              label: 'Amount (₱)',
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Amount is required';
                final n = double.tryParse(v.trim());
                if (n == null || n <= 0) return 'Enter a valid amount';
                if (n > maxPayable) return 'Overpayment not allowed';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('Method', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: PaymentMethod.values.map((m) {
                final selected = _method == m;
                return ChoiceChip(
                  label: Text(PaymentModel.methodLabel(m)),
                  selected: selected,
                  onSelected: (v) => setState(() => _method = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _noteController,
              label: 'Note (optional)',
              hint: 'e.g. Partial payment',
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text(
                'Paid at: ${_paidAt.toIso8601String().split('.')[0]}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _paidAt,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (date != null) setState(() => _paidAt = date);
              },
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Record Payment',
              onPressed: _saving ? null : _submit,
              loading: _saving,
            ),
          ],
        ),
      ),
    );

    if (widget.showAsDialog) {
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Payment'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: content,
        ),
      ),
    );
  }
}
