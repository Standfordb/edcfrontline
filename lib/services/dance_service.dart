import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dance.dart';

class DanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String studioId;
  final String seasonId;

  DanceService({required this.studioId, required this.seasonId});

  Stream<List<Dance>> getDances() {
    return _db.collection('dances')
        .where('seasonId', isEqualTo: seasonId)
        .where('studioId', isEqualTo: studioId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Dance.fromFirestore(doc)).toList());
  }

  Future<void> addDance(Dance dance) {
    return _db.collection('dances').add({
      ...dance.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> updateDance(Dance dance) {
    return _db.collection('dances').doc(dance.id).update({
      ...dance.toFirestore(),
      'studioId': studioId,
      'seasonId': seasonId,
    });
  }

  Future<void> deleteDance(String id) {
    return _db.collection('dances').doc(id).delete();
  }

  Future<Dance?> getDanceById(String id) async {
    final doc = await _db.collection('dances').doc(id).get();
    if (doc.exists) {
      return Dance.fromFirestore(doc);
    }
    return null;
  }

  Stream<List<Dance>> getFilteredDances(String? searchQuery) {
    return _db.collection('dances')
        .where('seasonId', isEqualTo: seasonId)
        .where('studioId', isEqualTo: studioId)
        .snapshots()
        .map((snapshot) {
      List<Dance> dances = snapshot.docs.map((doc) => Dance.fromFirestore(doc)).toList();
      if (searchQuery != null && searchQuery.isNotEmpty) {
        dances = dances.where((dance) =>
            dance.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
            (dance.style?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
            (dance.songTitle?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false)).toList();
      }
      return dances;
    });
  }
}
