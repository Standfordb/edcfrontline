import 'package:cloud_firestore/cloud_firestore.dart';

class StudioConfig {
  final String id;
  final String studioName;
  final String ownerId;

  StudioConfig({
    required this.id,
    required this.studioName,
    required this.ownerId,
  });

  factory StudioConfig.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudioConfig(
      id: doc.id,
      studioName: data['studioName'] ?? '',
      ownerId: data['ownerId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studioName': studioName,
      'ownerId': ownerId,
    };
  }

  StudioConfig copyWith({
    String? id,
    String? studioName,
    String? ownerId,
  }) {
    return StudioConfig(
      id: id ?? this.id,
      studioName: studioName ?? this.studioName,
      ownerId: ownerId ?? this.ownerId,
    );
  }
}
