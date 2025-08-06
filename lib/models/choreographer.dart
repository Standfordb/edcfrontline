import 'package:cloud_firestore/cloud_firestore.dart';

class Choreographer {
  final String id;
  final String name;
  final String studioId;
  final String seasonId;

  Choreographer({
    required this.id,
    required this.name,
    required this.studioId,
    required this.seasonId,
  });

  factory Choreographer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Choreographer(
      id: doc.id,
      name: data['name'] ?? '',
      studioId: data['studioId'] ?? '',
      seasonId: data['seasonId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'studioId': studioId,
      'seasonId': seasonId,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Choreographer && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
