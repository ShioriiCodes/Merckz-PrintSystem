import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/utils/app_error.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/session.dart';
import '../../../core/utils/ui_feedback.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/order_model.dart';
import '../../auth_gate.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/order_image.dart';
import '../../widgets/primary_button.dart';

/// Fast encoding form (UI only). Creates mock order and pops to list.
class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key, this.editOrder});

  /// If provided, prefill for edit (Phase 1: optional).
  final OrderModel? editOrder;

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _productTypeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _totalAmountController = TextEditingController();
  DateTime? _dueDate;
  final List<String> _imagePaths = [];
  bool _saving = false;
  static final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.editOrder != null) {
      final o = widget.editOrder!;
      _customerNameController.text = o.customerName;
      _contactController.text = o.contact ?? '';
      _productTypeController.text = o.productType;
      _quantityController.text = o.quantity?.toString() ?? '';
      _totalAmountController.text = o.totalAmount.toStringAsFixed(2);
      _dueDate = o.dueDate;
      _imagePaths.addAll(o.imageUrls);
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> picked = await _picker.pickMultiImage(
        imageQuality: 85,
      );
      if (picked.isEmpty || !mounted) return;
      setState(() {
        for (final x in picked) {
          if (x.path.isNotEmpty) _imagePaths.add(x.path);
        }
      });
    } catch (e) {
      if (mounted) {
        UiFeedback.showAppSnackBar(
          context,
          'Could not pick images: ${e is Exception ? e.toString() : e}',
          isError: true,
        );
      }
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _contactController.dispose();
    _productTypeController.dispose();
    _quantityController.dispose();
    _totalAmountController.dispose();
    super.dispose();
  }

  double get _totalAmount {
    final v = double.tryParse(_totalAmountController.text);
    return v ?? 0;
  }

  double get _paidAmount => 0; // Phase 1: no payments UI

  double get _balance => _totalAmount - _paidAmount;

  PaymentStatus get _paymentStatus =>
      OrderModel.paymentStatusFromAmount(_totalAmount, _paidAmount);

  Future<void> _submit() async {
    if (!Permissions.canCreateOrder(Session.role) && widget.editOrder == null) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    if (widget.editOrder != null && !Permissions.canUpdateOrder(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final draft = OrderModel(
        id: '',
        branchId: 'branch-main',
        createdByUid: AppAuthState.instance.email,
        customerName: _customerNameController.text.trim(),
        contact: _contactController.text.trim().isEmpty
            ? null
            : _contactController.text.trim(),
        productType: _productTypeController.text.trim(),
        quantity: int.tryParse(_quantityController.text),
        totalAmount: _totalAmount,
        paidAmount: _paidAmount,
        balance: _balance,
        paymentStatus: _paymentStatus,
        status: OrderStatus.newOrder,
        dueDate: _dueDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imageUrls: List.from(_imagePaths),
      );
      if (widget.editOrder != null) {
        final before = widget.editOrder!;
        final updated = await ordersService.updateOrder(
          draft.copyWith(
            id: before.id,
            createdAt: before.createdAt,
          ),
        );
        await auditLogsService.logOrderUpdated(before: before, after: updated);
        if (mounted) UiFeedback.showAppSnackBar(context, 'Order updated');
      } else {
        final created = await ordersService.createOrder(draft);
        await auditLogsService.logOrderCreated(created);
        if (mounted) UiFeedback.showAppSnackBar(context, 'Order created');
      }
      if (mounted) Navigator.of(context).pop();
    } on AppError catch (e) {
      if (mounted) UiFeedback.showAppSnackBar(context, e.message, isError: true);
    } catch (e) {
      if (mounted) {
        UiFeedback.showAppSnackBar(
          context,
          AppError.fromException(e, 'Could not save order').message,
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.editOrder != null ? 'Edit Order' : 'New Order',
      resizeToAvoidBottomInset: true,
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _customerNameController,
                label: 'Customer name',
                hint: 'Required',
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _contactController,
                label: 'Contact',
                hint: 'Optional',
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _productTypeController,
                label: 'Product type',
                hint: 'e.g. Tarpaulin, Stickers',
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _quantityController,
                label: 'Quantity',
                hint: 'Optional',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _totalAmountController,
                label: 'Total amount (₱)',
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(
                  _dueDate == null
                      ? 'Due date (optional)'
                      : 'Due: ${_dueDate!.toIso8601String().split('T').first}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Images', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(width: 8),
                  Text(
                    '${_imagePaths.length} selected',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._imagePaths.asMap().entries.map((e) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              OrderImage(
                                source: e.value,
                                width: 100,
                                height: 100,
                              ),
                              Positioned(
                                top: -4,
                                right: -4,
                                child: Material(
                                  color: Colors.red,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: () => setState(
                                        () => _imagePaths.removeAt(e.key)),
                                    customBorder: const CircleBorder(),
                                    child: const Icon(
                                      Icons.close,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Theme.of(context).colorScheme.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 32,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: widget.editOrder != null ? 'Save changes' : 'Create order',
                onPressed: _saving ? null : _submit,
                loading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
