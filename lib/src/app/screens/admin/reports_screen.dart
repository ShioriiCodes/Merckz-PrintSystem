import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/section_card.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/branches_repository.dart';
import '../../../data/repositories/orders_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _branchesRepo = BranchesRepository();
  final _ordersRepo = OrdersRepository();

  List<BranchDoc> _branches = const [];
  String? _branchId;
  late DateTimeRange _range;

  bool _loading = false;
  String? _csv;
  _ReportSummary? _summary;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _range = DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now);
    _init();
  }

  Future<void> _init() async {
    try {
      _branches = await _branchesRepo.listBranches();
      if (mounted) setState(() {});
    } catch (_) {
      // ignore
    }
  }

  Future<void> _generate() async {
    setState(() {
      _loading = true;
      _csv = null;
      _summary = null;
    });

    try {
      // Reuse OrdersRepository paging query style but one-shot for reports.
      // Cap reads to keep MVP safe.
      final filters = OrdersFilters(branchId: _branchId, range: _range);
      final page = await _ordersRepo.fetchOrdersPage(filters: filters, pageSize: 1000);
      final orders = page.orders;

      final csv = _buildCsv(orders);
      final summary = _summarize(orders);

      if (!mounted) return;
      setState(() {
        _loading = false;
        _csv = csv;
        _summary = summary;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate report.')),
      );
    }
  }

  String _buildCsv(List<OrderDoc> orders) {
    // Simple CSV (copy to clipboard MVP). Quotes where needed.
    final lines = <String>[];
    lines.add(
      [
        'orderId',
        'createdAt',
        'branchId',
        'customerName',
        'productType',
        'totalAmount',
        'paidAmount',
        'balance',
        'paymentStatus',
        'status',
      ].join(','),
    );

    for (final o in orders) {
      final created = o.createdAt?.toDate();
      lines.add(
        [
          _csvCell(o.id),
          _csvCell(created == null ? '' : created.toIso8601String()),
          _csvCell(o.branchId),
          _csvCell(o.customerName),
          _csvCell(o.productType),
          o.totalAmount.toStringAsFixed(2),
          o.paidAmount.toStringAsFixed(2),
          o.balance.toStringAsFixed(2),
          _csvCell(o.paymentStatus),
          _csvCell(o.status),
        ].join(','),
      );
    }
    return lines.join('\n');
  }

  String _csvCell(String v) {
    final s = v.replaceAll('"', '""');
    if (s.contains(',') || s.contains('\n') || s.contains('\r')) {
      return '"$s"';
    }
    return s;
  }

  _ReportSummary _summarize(List<OrderDoc> orders) {
    double total = 0;
    double paid = 0;
    double bal = 0;
    final byStatus = <String, int>{};
    final byPayment = <String, int>{};

    for (final o in orders) {
      total += o.totalAmount;
      paid += o.paidAmount;
      bal += o.balance;
      byStatus[o.status] = (byStatus[o.status] ?? 0) + 1;
      byPayment[o.paymentStatus] = (byPayment[o.paymentStatus] ?? 0) + 1;
    }

    return _ReportSummary(
      count: orders.length,
      totalAmount: total,
      totalPaid: paid,
      totalBalance: bal,
      byStatus: byStatus,
      byPayment: byPayment,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final summary = _summary;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.x4),
      children: [
        SectionCard(
          title: 'Report Filters',
          trailing: TextButton(
            onPressed: _loading
                ? null
                : () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2022),
                      lastDate: DateTime(2100),
                      initialDateRange: _range,
                    );
                    if (picked == null) return;
                    setState(() => _range = picked);
                  },
            child: const Text('Pick range'),
          ),
          child: Column(
            children: [
              DropdownButtonFormField<String?>(
                key: ValueKey(_branchId),
                initialValue: _branchId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Branch',
                  helperText: 'All branches by default.',
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All branches')),
                  for (final b in _branches)
                    DropdownMenuItem(value: b.id, child: Text(b.displayName)),
                ],
                onChanged: _loading ? null : (v) => setState(() => _branchId = v),
              ),
              const SizedBox(height: AppSpacing.x3),
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Date range'),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Formatters.date(_range.start)} — ${Formatters.date(_range.end)}',
                      ),
                    ),
                    Icon(Icons.date_range_rounded, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x3),
              FilledButton.icon(
                onPressed: _loading ? null : _generate,
                icon: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.table_view_outlined),
                label: const Text('Generate'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        if (summary == null)
          const EmptyState(
            icon: Icons.bar_chart_outlined,
            title: 'No report yet',
            message: 'Pick filters and generate a report.',
          )
        else ...[
          SectionCard(
            title: 'Summary',
            trailing: Text('${summary.count} orders'),
            child: Column(
              children: [
                _SummaryRow(label: 'Total Amount', value: Formatters.php(summary.totalAmount)),
                _SummaryRow(label: 'Total Paid', value: Formatters.php(summary.totalPaid)),
                _SummaryRow(label: 'Total Balance', value: Formatters.php(summary.totalBalance)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          SectionCard(
            title: 'Export CSV',
            trailing: Text(
              'Capped 1000',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: (_csv == null || _csv!.isEmpty)
                      ? null
                      : () async {
                          await Clipboard.setData(
                            ClipboardData(text: _csv!),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('CSV copied to clipboard.')),
                          );
                        },
                  child: const Text('Copy CSV to clipboard'),
                ),
                const SizedBox(height: AppSpacing.x3),
                if (_csv != null)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.x3),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadii.m),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      _csv!,
                      maxLines: 10,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontFamily: 'monospace'),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.x6),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ReportSummary {
  const _ReportSummary({
    required this.count,
    required this.totalAmount,
    required this.totalPaid,
    required this.totalBalance,
    required this.byStatus,
    required this.byPayment,
  });

  final int count;
  final double totalAmount;
  final double totalPaid;
  final double totalBalance;
  final Map<String, int> byStatus;
  final Map<String, int> byPayment;
}

