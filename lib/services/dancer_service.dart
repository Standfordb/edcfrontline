import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dancer.dart';

class DancerService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String studioId;
  final String seasonId;

  DancerService({required this.studioId, required this.seasonId});

  Stream<List<Dancer>> getDancers() {
    return _db.collection('dancers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Dancer.fromFirestore(doc)).toList());
  }

  Future<void> addDancer(Dancer dancer) {
    return _db.collection('dancers').add({
      ...dancer.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> updateDancer(Dancer dancer) {
    return _db.collection('dancers').doc(dancer.id).update({
      ...dancer.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> deleteDancer(String id) {
    return _db.collection('dancers').doc(id).delete();
  }

  Future<List<Dancer>> getDancerByIds(List<String> ids) async {
    if (ids.isEmpty) {
      return [];
    }
    final snapshot = await _db.collection('dancers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .where(FieldPath.documentId, whereIn: ids)
        .get();
    return snapshot.docs.map((doc) => Dancer.fromFirestore(doc)).toList();
  }

  Future<List<Dancer>> getDancersForImport({bool excludeSeniors = true}) async {
    QuerySnapshot snapshot = await _db.collection('dancers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .get();
    List<Dancer> dancers = snapshot.docs.map((doc) => Dancer.fromFirestore(doc)).toList();

    if (excludeSeniors) {
      dancers = dancers.where((dancer) => dancer.schoolGrade.toLowerCase() != 'senior').toList();
    }
    return dancers;
  }

  Stream<List<Dancer>> getFilteredDancers(String? searchQuery) {
    return _db.collection('dancers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .snapshots()
        .map((snapshot) {
      List<Dancer> dancers = snapshot.docs.map((doc) => Dancer.fromFirestore(doc)).toList();
      if (searchQuery != null && searchQuery.isNotEmpty) {
        dancers = dancers.where((dancer) =>
            dancer.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();
      }
      return dancers;
    });
  }
}
