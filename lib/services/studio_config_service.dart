import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/studio_config.dart';

class StudioConfigService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _currentUserId => _auth.currentUser?.uid;

  Stream<List<StudioConfig>> getStudioConfigsForCurrentUser() {
    if (_currentUserId == null) return Stream.value([]);
    return _db.collection('studio_config')
        .where('ownerId', isEqualTo: _currentUserId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => StudioConfig.fromFirestore(doc)).toList());
  }

  Future<void> addStudioConfig(StudioConfig config) {
    if (_currentUserId == null) throw Exception('User not logged in.');
    return _db.collection('studio_config').add(config.toFirestore());
  }

  Future<void> updateStudioConfig(StudioConfig config) {
    if (_currentUserId == null) throw Exception('User not logged in.');
    return _db.collection('studio_config').doc(config.id).update(config.toFirestore());
  }

  Future<void> deleteStudioConfig(String studioId) {
    if (_currentUserId == null) throw Exception('User not logged in.');
    return _db.collection('studio_config').doc(studioId).delete();
  }

  Stream<StudioConfig?> getStudioConfigById(String studioId) {
    if (_currentUserId == null) return Stream.value(null);
    return _db.collection('studio_config').doc(studioId).snapshots().map((doc) {
      if (doc.exists) {
        return StudioConfig.fromFirestore(doc);
      } else {
        return null;
      }
    });
  }
}