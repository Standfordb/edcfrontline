import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/choreographer.dart';

class ChoreographerService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String studioId;
  final String seasonId;

  ChoreographerService({required this.studioId, required this.seasonId});

  Stream<List<Choreographer>> getChoreographers() {
    return _db.collection('choreographers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Choreographer.fromFirestore(doc)).toList());
  }

  Future<void> addChoreographer(Choreographer choreographer) {
    return _db.collection('choreographers').add({
      ...choreographer.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> updateChoreographer(Choreographer choreographer) {
    return _db.collection('choreographers').doc(choreographer.id).update({
      ...choreographer.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> deleteChoreographer(String id) {
    return _db.collection('choreographers').doc(id).delete();
  }

  Future<Choreographer?> getChoreographerById(String id) async {
    final doc = await _db.collection('choreographers').doc(id).get();
    if (doc.exists) {
      final choreographer = Choreographer.fromFirestore(doc);
      if (choreographer.studioId == studioId && choreographer.seasonId == seasonId) {
        return choreographer;
      }
    }
    return null;
  }

  Stream<List<Choreographer>> getFilteredChoreographers(String? searchQuery) {
    return _db.collection('choreographers')
        .where('studioId', isEqualTo: studioId)
        .where('seasonId', isEqualTo: seasonId)
        .snapshots()
        .map((snapshot) {
      List<Choreographer> choreographers = snapshot.docs.map((doc) => Choreographer.fromFirestore(doc)).toList();
      if (searchQuery != null && searchQuery.isNotEmpty) {
        choreographers = choreographers.where((choreographer) =>
            choreographer.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();
      }
      return choreographers;
    });
  }
}
