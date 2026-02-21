import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/cutoff_model.dart';
import 'cutoffs_repository.dart';

/// Firestore implementation for cutoffs collection.
class FirestoreCutoffsRepository implements CutoffsRepository {
  FirestoreCutoffsRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'cutoffs';

  @override
  Future<CutoffModel?> getCutoff({
    required String branchId,
    required String dateKey,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('branchId', isEqualTo: branchId)
          .where('date', isEqualTo: dateKey)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) return null;
      final d = snapshot.docs.first;
      final map = Map<String, dynamic>.from(d.data());
      map['id'] = d.id;
      final createdAt = map['createdAt'];
      if (createdAt is Timestamp) {
        map['createdAt'] = createdAt.toDate().toIso8601String();
      }
      return CutoffModel.fromMap(map, id: d.id);
    } catch (e, st) {
      assert(() {
        // ignore: avoid_print
        print('Cutoffs getCutoff failed: $e\n$st');
        return true;
      }());
      rethrow;
    }
  }

  @override
  Future<void> createCutoff(CutoffModel cutoff) async {
    try {
      final data = cutoff.toMap();
      data['createdAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(_collection).add(data);
    } catch (e, st) {
      assert(() {
        // ignore: avoid_print
        print('Cutoffs createCutoff failed: $e\n$st');
        return true;
      }());
      rethrow;
    }
  }
}
