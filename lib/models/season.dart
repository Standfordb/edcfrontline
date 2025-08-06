import 'package:cloud_firestore/cloud_firestore.dart';

class Season {
  final String id;
  final String name;
  final bool isActive;
  final Timestamp createdAt;
  final String studioId;

  Season({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
    required this.studioId,
  });

  factory Season.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Season(
      id: doc.id,
      name: data['name'] ?? '',
      isActive: data['isActive'] ?? false,
      createdAt: data['createdAt'] ?? Timestamp.now(),
      studioId: data['studioId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'isActive': isActive,
      'createdAt': createdAt,
      'studioId': studioId,
    };
  }
}
