import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/season.dart';

class SeasonService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String studioId;

  SeasonService({required this.studioId});

  Stream<List<Season>> getSeasons() {
    return _db.collection('seasons').where('studioId', isEqualTo: studioId).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Season.fromFirestore(doc)).toList());
  }

  Future<String> addSeason(Season season) async {
    final docRef = await _db.collection('seasons').add({
      ...season.toFirestore(),
      'studioId': studioId,
    });
    return docRef.id;
  }

  Future<void> updateSeason(Season season) {
    return _db.collection('seasons').doc(season.id).update({
      ...season.toFirestore(),
      'studioId': studioId,
    });
  }

  Future<void> deleteSeason(String id) {
    return _db.collection('seasons').doc(id).delete();
  }

  Future<void> setActiveSeason(String seasonId) async {
    // Set all seasons for the current studio to inactive
    final QuerySnapshot snapshot = await _db.collection('seasons').where('studioId', isEqualTo: studioId).where('isActive', isEqualTo: true).get();
    for (DocumentSnapshot doc in snapshot.docs) {
      await doc.reference.update({'isActive': false});
    }
    // Set the selected season to active
    await _db.collection('seasons').doc(seasonId).update({'isActive': true});
  }
}
