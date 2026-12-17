import 'package:equatable/equatable.dart';

class StickyNote extends Equatable {
  final String id;
  final String content;
  final String authorName;
  final int colorValue;
  final double x;
  final double y;
  final DateTime updatedAt;

  const StickyNote({
    required this.id,
    required this.content,
    required this.authorName,
    required this.colorValue,
    required this.x,
    required this.y,
    required this.updatedAt,
  });

  StickyNote copyWith({
    String? content,
    int? colorValue,
    double? x,
    double? y,
    DateTime? updatedAt,
  }) {
    return StickyNote(
      id: id,
      content: content ?? this.content,
      authorName: authorName,
      colorValue: colorValue ?? this.colorValue,
      x: x ?? this.x,
      y: y ?? this.y,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'authorName': authorName,
        'colorValue': colorValue,
        'x': x,
        'y': y,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory StickyNote.fromJson(Map<String, dynamic> json) {
    return StickyNote(
      id: json['id'] as String,
      content: json['content'] as String,
      authorName: json['authorName'] as String,
      colorValue: json['colorValue'] as int,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, content, authorName, colorValue, x, y, updatedAt];
}