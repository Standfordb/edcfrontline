import 'package:cloud_firestore/cloud_firestore.dart';

class Dancer {
  final String id;
  final String name;
  final Timestamp dateOfBirth;
  final String schoolGrade;
  final String studioId;
  final String seasonId;

  Dancer({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    required this.schoolGrade,
    required this.studioId,
    required this.seasonId,
  });

  factory Dancer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Dancer(
      id: doc.id,
      name: data['name'] ?? '',
      dateOfBirth: data['dateOfBirth'] ?? Timestamp.now(),
      schoolGrade: data['schoolGrade'] ?? '',
      studioId: data['studioId'] ?? '',
      seasonId: data['seasonId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'dateOfBirth': dateOfBirth,
      'schoolGrade': schoolGrade,
      'studioId': studioId,
      'seasonId': seasonId,
    };
  }
}


