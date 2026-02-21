import 'package:flutter/material.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/permissions.dart';
import '../../../../core/utils/session.dart';
import '../../../../core/utils/ui_feedback.dart';
import '../../../../data/services/orders_service_locator.dart';
import '../../../../domain/models/cutoff_model.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../widgets/loading_view.dart';
import '../../../widgets/money_text.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/role_guard.dart';
import '../../../widgets/status_chip.dart';

/// Daily cut-off: date selector, summary cards, breakdown, Close Day (Manager only).
class DailyCutoffScreen extends StatefulWidget {
  const DailyCutoffScreen({super.key});

  @override
  State<DailyCutoffScreen> createState() => _DailyCutoffScreenState();
}

class _DailyCutoffScreenState extends State<DailyCutoffScreen> {
  DateTime _selectedDate = DateTime.now();
  CutoffModel? _cutoff;
  CutoffTotals? _liveTotals;
  bool _loading = true;
  bool _closing = false;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String get _dateKey => AppDateUtils.formatDate(_selectedDate);

  Future<void> _load() async {
    setState(() => _loading = true);
    final branchId = Session.branchId;
    final cutoff = await cutoffService.getCutoff(
        branchId: branchId, dateKey: _dateKey);
    final totals = await cutoffService.computeDailyTotals(
        branchId: branchId, day: _selectedDate);
    if (mounted) {
      setState(() {
        _cutoff = cutoff;
        _liveTotals = totals;
        _loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _load();
    }
  }

  Future<void> _closeDay() async {
    if (!mounted) return;
    if (!Permissions.canCreateCutoff(Session.role)) {
      UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    final existing = await cutoffService.getCutoff(
        branchId: Session.branchId, dateKey: _dateKey);
    if (existing != null) {
      if (mounted) {
        UiFeedback.showAppSnackBar(context, 'Already closed', isError: true);
      }
      return;
    }
    final totals = _liveTotals ?? await cutoffService.computeDailyTotals(
        branchId: Session.branchId, day: _selectedDate);
    if (!mounted) return;
    final confirmed = await UiFeedback.showConfirmDialog(
      context,
      title: 'Close Day?',
      message: 'This will save a snapshot of today\'s totals. You cannot change it later.',
      confirmText: 'Close Day',
      cancelText: 'Cancel',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;
    setState(() => _closing = true);
    try {
      final cutoff = CutoffModel(
        id: '',
        branchId: Session.branchId,
        date: _dateKey,
        createdAt: DateTime.now(),
        createdByUid: Session.uid,
        totals: totals,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      await cutoffService.createCutoff(cutoff);
      if (mounted) {
        UiFeedback.showAppSnackBar(context, 'Day closed');
        _load();
      }
    } catch (e) {
      if (mounted) {
        UiFeedback.showAppSnackBar(context, 'Failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _closing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return AppScaffold(
      title: 'Daily Cut-Off',
      child: _loading
          ? const LoadingView()
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: const Text('Date'),
                    subtitle: Text(_dateKey),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 16),
                  _cutoff != null
                      ? StatusChip(
                          label: 'Closed',
                          variant: StatusChipVariant.success,
                        )
                      : StatusChip(
                          label: 'Open',
                          variant: StatusChipVariant.warning,
                        ),
                  const SizedBox(height: 24),
                  _buildKpiGrid(
                    context,
                    isTablet,
                    _cutoff?.totals ?? _liveTotals ?? CutoffTotals.zero(),
                  ),
                  const SizedBox(height: 24),
                  _buildBreakdown(
                      context,
                      _cutoff?.totals ?? _liveTotals ?? CutoffTotals.zero()),
                  const SizedBox(height: 24),
                  if (_cutoff?.note != null && _cutoff!.note!.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Note',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text(_cutoff!.note!),
                          ],
                        ),
                      ),
                    ),
                  if (_cutoff == null) ...[
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        hintText: 'e.g. End of day notes',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    RoleGuard(
                      allowed: Permissions.canCreateCutoff(Session.role),
                      child: PrimaryButton(
                        label: 'Close Day',
                        onPressed: _closing ? null : _closeDay,
                        loading: _closing,
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildKpiGrid(
      BuildContext context, bool isTablet, CutoffTotals t) {
    final crossAxisCount = isTablet ? 3 : 2;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _KpiCard(
          title: 'Sales Today',
          value: MoneyText(t.salesTotal, emphasis: true),
        ),
        _KpiCard(
          title: 'Collected Today',
          value: MoneyText(t.collectedTotal, emphasis: true),
        ),
        _KpiCard(
          title: 'Outstanding Balance',
          value: MoneyText(t.outstandingBalanceSnapshot),
        ),
      ],
    );
  }

  Widget _buildBreakdown(BuildContext context, CutoffTotals t) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Breakdown',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Orders count'),
              trailing: Text('${t.ordersCount}'),
            ),
            ListTile(
              title: const Text('Cancelled count'),
              trailing: Text('${t.cancelledCount}'),
            ),
            const Divider(height: 1),
            Text('Payments by method',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ListTile(
              title: const Text('Cash'),
              trailing: MoneyText(t.byMethod['cash'] ?? 0),
            ),
            ListTile(
              title: const Text('GCash'),
              trailing: MoneyText(t.byMethod['gcash'] ?? 0),
            ),
            ListTile(
              title: const Text('Bank'),
              trailing: MoneyText(t.byMethod['bank'] ?? 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.title, required this.value});

  final String title;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            value,
          ],
        ),
      ),
    );
  }
}
