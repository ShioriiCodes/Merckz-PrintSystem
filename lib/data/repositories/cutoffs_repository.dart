import '../../domain/models/cutoff_model.dart';

/// Abstract cutoffs repository. One cutoff per branch per date (enforced at app level).
abstract class CutoffsRepository {
  Future<CutoffModel?> getCutoff({
    required String branchId,
    required String dateKey,
  });

  Future<void> createCutoff(CutoffModel cutoff);
}
