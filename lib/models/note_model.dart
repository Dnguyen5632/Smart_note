import 'package:uuid/uuid.dart';

class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String studentName;
  final String studentId;

  Note({
    String? id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.studentName,
    required this.studentId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Chuyển đổi Note thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'studentName': studentName,
      'studentId': studentId,
    };
  }

  /// Tạo Note từ JSON
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      studentName: json['studentName'],
      studentId: json['studentId'],
    );
  }

  /// Lấy tóm tắt nội dung (tối đa 3 dòng)
  String getSummary() {
    final lines = content.split('\n');
    final summary = lines.take(3).join('\n');
    if (lines.length > 3) {
      return summary + '...';
    }
    return summary.length > 100 ? summary.substring(0, 100) + '...' : summary;
  }

  /// Tạo bản sao với các thuộc tính mới
  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? studentName,
    String? studentId,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
    );
  }
}
