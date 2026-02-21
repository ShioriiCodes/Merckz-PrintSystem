import 'package:flutter/material.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/section_card.dart';
import '../../../core/theme/spacing.dart';
import '../../../data/repositories/branches_repository.dart';
import 'branch_details_screen.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen({super.key});

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final _repo = BranchesRepository();
  late Future<List<BranchDoc>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.listBranches();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _future = _repo.listBranches());
        await _future;
      },
      child: FutureBuilder<List<BranchDoc>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.x4),
              children: const [
                EmptyState(
                  icon: Icons.error_outline,
                  title: 'Failed to load branches',
                  message: 'Please pull to refresh and try again.',
                ),
              ],
            );
          }

          final branches = snap.data ?? const <BranchDoc>[];
          if (branches.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.x4),
              children: const [
                EmptyState(
                  icon: Icons.store_outlined,
                  title: 'No branches yet',
                  message: 'Create branches in Firestore to see them here.',
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4),
            children: [
              SectionCard(
                title: 'Branches',
                trailing: Text(
                  '${branches.length}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                child: Column(
                  children: [
                    for (final b in branches) ...[
                      _BranchTile(
                        branch: b,
                        onOpen: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  BranchDetailsScreen(branchId: b.id),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.x2),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
            ],
          );
        },
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  const _BranchTile({required this.branch, required this.onOpen});
  final BranchDoc branch;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadii.s),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: const Icon(Icons.store_rounded),
        ),
        title: Text(branch.displayName),
        subtitle: (branch.name == null || branch.name!.trim().isEmpty)
            ? Text('Branch ID: ${branch.id}')
            : Text('ID: ${branch.id}'),
        trailing: TextButton(
          onPressed: onOpen,
          child: const Text('Stats'),
        ),
        onTap: onOpen,
      ),
    );
  }
}

