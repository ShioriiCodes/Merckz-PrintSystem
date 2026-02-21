import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/section_card.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/branches_repository.dart';
import '../../../data/repositories/orders_repository.dart';
import 'order_details_screen.dart';
import 'widgets/order_tile.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final _branchesRepo = BranchesRepository();
  final _ordersRepo = OrdersRepository();

  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  List<BranchDoc> _branches = const [];
  String? _branchId;
  String? _status;
  String? _paymentStatus;
  DateTimeRange? _range;

  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = true;
  DocumentSnapshot<Map<String, dynamic>>? _cursor;
  final List<OrderDoc> _orders = [];

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _range = DateTimeRange(
      start: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29)),
      end: now,
    );
    _init();
    _scroll.addListener(_maybeLoadMore);
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() => _loading = true);
    try {
      _branches = await _branchesRepo.listBranches();
    } catch (_) {
      // Non-fatal; branch dropdown will just be empty.
    }
    await _reload();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  OrdersFilters _currentFilters() {
    return OrdersFilters(
      branchId: _branchId,
      status: _status,
      paymentStatus: _paymentStatus,
      range: _range,
    );
  }

  Future<void> _reload() async {
    _cursor = null;
    _hasMore = true;
    _orders.clear();
    await _loadNextPage();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _maybeLoadMore() {
    if (_loadingMore || !_hasMore) return;
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 360) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _ordersRepo.fetchOrdersPage(
        filters: _currentFilters(),
        pageSize: 20,
        startAfter: _cursor,
      );
      _orders.addAll(page.orders);
      _cursor = page.lastDoc;
      _hasMore = page.hasMore;
    } catch (_) {
      // Keep existing list; user can pull-to-refresh.
      _hasMore = false;
    } finally {
      if (mounted) {
        setState(() => _loadingMore = false);
      }
    }
  }

  List<OrderDoc> _applySearch(List<OrderDoc> input) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return input;
    return input.where((o) {
      final c = o.customerName.toLowerCase();
      final p = o.productType.toLowerCase();
      return c.contains(q) || p.contains(q) || o.id.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final visible = _applySearch(_orders);

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(AppSpacing.x4),
        children: [
          _FiltersCard(
            branches: _branches,
            branchId: _branchId,
            status: _status,
            paymentStatus: _paymentStatus,
            range: _range,
            searchController: _searchCtrl,
            onChanged: () async {
              setState(() {});
              await _reload();
            },
            onPickRange: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2022),
                lastDate: DateTime(2100),
                initialDateRange: _range,
              );
              if (picked == null) return;
              setState(() => _range = picked);
              await _reload();
            },
            onQuickRange: (days) async {
              final now = DateTime.now();
              setState(() {
                _range = DateTimeRange(
                  start: DateTime(now.year, now.month, now.day)
                      .subtract(Duration(days: days - 1)),
                  end: now,
                );
              });
              await _reload();
            },
            onReset: () async {
              final now = DateTime.now();
              setState(() {
                _branchId = null;
                _status = null;
                _paymentStatus = null;
                _range = DateTimeRange(
                  start: DateTime(now.year, now.month, now.day)
                      .subtract(const Duration(days: 29)),
                  end: now,
                );
                _searchCtrl.clear();
              });
              await _reload();
            },
            setBranchId: (v) => setState(() => _branchId = v),
            setStatus: (v) => setState(() => _status = v),
            setPaymentStatus: (v) => setState(() => _paymentStatus = v),
          ),
          const SizedBox(height: AppSpacing.x4),
          if (visible.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders found',
              message: 'Try adjusting filters or pull to refresh.',
            )
          else
            Column(
              children: [
                for (final o in visible) ...[
                  AdminOrderTile(
                    order: o,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdminOrderDetailsScreen(orderId: o.id),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.x2),
                ],
              ],
            ),
          if (_loadingMore) ...[
            const SizedBox(height: AppSpacing.x2),
            const Center(child: CircularProgressIndicator()),
          ] else if (_hasMore) ...[
            const SizedBox(height: AppSpacing.x2),
            Center(
              child: TextButton(
                onPressed: _loadNextPage,
                child: const Text('Load more'),
              ),
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.x2),
            Center(
              child: Text(
                'End of results',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.x6),
        ],
      ),
    );
  }
}

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.branches,
    required this.branchId,
    required this.status,
    required this.paymentStatus,
    required this.range,
    required this.searchController,
    required this.onChanged,
    required this.onPickRange,
    required this.onQuickRange,
    required this.onReset,
    required this.setBranchId,
    required this.setStatus,
    required this.setPaymentStatus,
  });

  final List<BranchDoc> branches;
  final String? branchId;
  final String? status;
  final String? paymentStatus;
  final DateTimeRange? range;
  final TextEditingController searchController;
  final VoidCallback onChanged;
  final Future<void> Function() onPickRange;
  final Future<void> Function(int days) onQuickRange;
  final Future<void> Function() onReset;
  final ValueChanged<String?> setBranchId;
  final ValueChanged<String?> setStatus;
  final ValueChanged<String?> setPaymentStatus;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final r = range;
    final rangeLabel =
        (r == null) ? 'All time' : '${Formatters.date(r.start)} — ${Formatters.date(r.end)}';

    return SectionCard(
      title: 'Filters',
      trailing: TextButton(onPressed: onReset, child: const Text('Reset')),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: const InputDecoration(
              labelText: 'Search',
              helperText: 'Search in loaded results (customer/product/order ID).',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              final items = [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey(branchId),
                    initialValue: branchId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Branch'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All')),
                      for (final b in branches)
                        DropdownMenuItem(value: b.id, child: Text(b.displayName)),
                    ],
                    onChanged: (v) {
                      setBranchId(v);
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.x3, height: AppSpacing.x3),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey(status),
                    initialValue: status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: 'new', child: Text('New')),
                      DropdownMenuItem(value: 'printing', child: Text('Printing')),
                      DropdownMenuItem(value: 'ready', child: Text('Ready')),
                      DropdownMenuItem(value: 'released', child: Text('Released')),
                      DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                    ],
                    onChanged: (v) {
                      setStatus(v);
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.x3, height: AppSpacing.x3),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    key: ValueKey(paymentStatus),
                    initialValue: paymentStatus,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Payment'),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All')),
                      DropdownMenuItem(value: 'unpaid', child: Text('Unpaid')),
                      DropdownMenuItem(value: 'partial', child: Text('Partial')),
                      DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    ],
                    onChanged: (v) {
                      setPaymentStatus(v);
                      onChanged();
                    },
                  ),
                ),
              ];

              if (wide) {
                return Row(children: items);
              }
              return Column(
                children: [
                  items[0],
                  const SizedBox(height: AppSpacing.x3),
                  items[2],
                  const SizedBox(height: AppSpacing.x3),
                  items[4],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.x3),
          InputDecorator(
            decoration: InputDecoration(
              labelText: 'Date range',
              helperText: rangeLabel,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _QuickRangeChip(label: '7d', onTap: () => onQuickRange(7)),
                      _QuickRangeChip(label: '30d', onTap: () => onQuickRange(30)),
                      _QuickRangeChip(label: '90d', onTap: () => onQuickRange(90)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Pick date range',
                  onPressed: onPickRange,
                  icon: Icon(Icons.date_range_rounded, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickRangeChip extends StatelessWidget {
  const _QuickRangeChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
    );
  }
}

