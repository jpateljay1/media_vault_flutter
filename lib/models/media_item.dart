import 'dart:convert';

enum MediaType { image, video }

class MediaItem {
  final String id;
  final String filePath;
  final MediaType type;
  final DateTime dateAdded;
  final String originalName;

  MediaItem({
    required this.id,
    required this.filePath,
    required this.type,
    required this.dateAdded,
    required this.originalName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'filePath': filePath,
      'type': type.name,
      'dateAdded': dateAdded.toIso8601String(),
      'originalName': originalName,
    };
  }

  factory MediaItem.fromMap(Map<String, dynamic> map) {
    return MediaItem(
      id: map['id'],
      filePath: map['filePath'],
      type: MediaType.values.firstWhere((e) => e.name == map['type']),
      dateAdded: DateTime.parse(map['dateAdded']),
      originalName: map['originalName'],
    );
  }

  String toJson() => jsonEncode(toMap());
  factory MediaItem.fromJson(String source) => MediaItem.fromMap(jsonDecode(source));
}
