import 'package:cloud_firestore/cloud_firestore.dart';

class BranchDoc {
  const BranchDoc({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String? name;
  final Timestamp? createdAt;

  String get displayName => (name == null || name!.trim().isEmpty) ? id : name!;

  factory BranchDoc.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data() ?? const <String, dynamic>{};
    final createdAt = data['createdAt'];
    return BranchDoc(
      id: snap.id,
      name: data['name'] as String?,
      createdAt: createdAt is Timestamp ? createdAt : null,
    );
  }
}

class BranchesRepository {
  BranchesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<BranchDoc>> listBranches({int limit = 200}) async {
    // Prefer name ordering when present; missing fields are sorted first.
    try {
      final snap = await _firestore
          .collection('branches')
          .orderBy('name')
          .limit(limit)
          .get();
      return snap.docs.map(BranchDoc.fromSnapshot).toList();
    } on FirebaseException {
      final snap = await _firestore
          .collection('branches')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map(BranchDoc.fromSnapshot).toList();
    }
  }

  Future<BranchDoc?> getBranch(String branchId) async {
    final doc = await _firestore.collection('branches').doc(branchId).get();
    if (!doc.exists) return null;
    return BranchDoc.fromSnapshot(doc);
  }
}

