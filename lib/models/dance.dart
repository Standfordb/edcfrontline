import 'package:cloud_firestore/cloud_firestore.dart';

enum DanceCategory {
  solo,
  duo,
  trio,
  smallGroup,
  largeGroup,
  line,
  unknown,
}

extension DanceCategoryExtension on DanceCategory {
  String toDisplayString() {
    switch (this) {
      case DanceCategory.solo:
        return 'Solo';
      case DanceCategory.duo:
        return 'Duo';
      case DanceCategory.trio:
        return 'Trio';
      case DanceCategory.smallGroup:
        return 'Small Group';
      case DanceCategory.largeGroup:
        return 'Large Group';
      case DanceCategory.line:
        return 'Line';
      case DanceCategory.unknown:
        return 'Unknown';
    }
  }
}

class Dance {
  final String id;
  final String seasonId;
  final String title;
  final String? choreographerId;
  final String? style;
  final String? songTitle;
  final String? songLength;
  final List<String> dancerIds;
  final DanceCategory? category;
  final Timestamp createdAt;
  final Timestamp updatedAt;
  final String studioId;

  Dance({
    required this.id,
    required this.seasonId,
    required this.title,
    this.choreographerId,
    this.style,
    this.songTitle,
    this.songLength,
    required this.dancerIds,
    this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.studioId,
  });

  factory Dance.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Dance(
      id: doc.id,
      seasonId: data['seasonId'] ?? '',
      title: data['title'] ?? '',
      choreographerId: data['choreographerId'],
      style: data['style'],
      songTitle: data['songTitle'],
      songLength: data['songLength'],
      dancerIds: List<String>.from(data['dancerIds'] ?? []),
      category: DanceCategory.values.firstWhere(
        (e) => e.toString() == 'DanceCategory.${data['category']}',
        orElse: () => DanceCategory.unknown,
      ),
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
      studioId: data['studioId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'seasonId': seasonId,
      'title': title,
      if (choreographerId != null) 'choreographerId': choreographerId,
      if (style != null) 'style': style,
      if (songTitle != null) 'songTitle': songTitle,
      if (songLength != null) 'songLength': songLength,
      'dancerIds': dancerIds,
      if (category != null) 'category': category!.name,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'studioId': studioId,
    };
  }

  Dance copyWith({
    String? id,
    String? seasonId,
    String? title,
    String? choreographerId,
    String? style,
    String? songTitle,
    String? songLength,
    List<String>? dancerIds,
    DanceCategory? category,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    String? studioId,
  }) {
    return Dance(
      id: id ?? this.id,
      seasonId: seasonId ?? this.seasonId,
      title: title ?? this.title,
      choreographerId: choreographerId ?? this.choreographerId,
      style: style ?? this.style,
      songTitle: songTitle ?? this.songTitle,
      songLength: songLength ?? this.songLength,
      dancerIds: dancerIds ?? this.dancerIds,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      studioId: studioId ?? this.studioId,
    );
  }
}
