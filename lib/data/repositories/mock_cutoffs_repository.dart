import '../../domain/models/cutoff_model.dart';
import 'cutoffs_repository.dart';

/// In-memory cutoffs. For UI testing when Firestore is not wired.
class MockCutoffsRepository implements CutoffsRepository {
  final List<CutoffModel> _cutoffs = [];

  @override
  Future<CutoffModel?> getCutoff({
    required String branchId,
    required String dateKey,
  }) async {
    try {
      return _cutoffs.firstWhere((c) =>
          c.branchId == branchId && c.date == dateKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> createCutoff(CutoffModel cutoff) async {
    final existing = await getCutoff(
        branchId: cutoff.branchId, dateKey: cutoff.date);
    if (existing != null) {
      throw StateError('Cutoff already exists for ${cutoff.date}');
    }
    final id = cutoff.id.isEmpty
        ? 'cutoff-${cutoff.branchId}-${cutoff.date}-${DateTime.now().millisecondsSinceEpoch}'
        : cutoff.id;
    _cutoffs.add(cutoff.copyWith(id: id));
  }
}
