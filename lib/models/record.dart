import 'package:intl/intl.dart';

class Record {
  final int? id;
  final int? userId;
  final int categoryId;
  final String title;
  final String? description;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Record({
    this.id,
    this.userId,
    required this.categoryId,
    required this.title,
    this.description,
    this.imagePath,
    required this.createdAt,
    this.updatedAt,
  });

  Record copyWith({
    int? id,
    int? userId,
    int? categoryId,
    String? title,
    String? description,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Record(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'categoryId': categoryId,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static Record fromMap(Map<String, dynamic> map) {
    return Record(
      id: map['id'],
      userId: map['userId'],
      categoryId: map['categoryId'],
      title: map['title'],
      description: map['description'],
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  String get formattedCreatedAt {
    return DateFormat('yyyy-MM-dd HH:mm').format(createdAt);
  }

  String get formattedUpdatedAt {
    if (updatedAt == null) return '';
    return DateFormat('yyyy-MM-dd HH:mm').format(updatedAt!);
  }
}
