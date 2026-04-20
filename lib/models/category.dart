class Category {
  final int? id;
  final int? userId;
  final String name;
  final CategoryType type;
  final String? icon;
  final int colorValue;

  Category({
    this.id,
    this.userId,
    required this.name,
    required this.type,
    this.icon,
    required this.colorValue,
  });

  Category copyWith({
    int? id,
    int? userId,
    String? name,
    CategoryType? type,
    String? icon,
    int? colorValue,
  }) {
    return Category(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'type': type.index,
      'icon': icon,
      'colorValue': colorValue,
    };
  }

  static Category fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      type: CategoryType.values[map['type']],
      icon: map['icon'],
      colorValue: map['colorValue'],
    );
  }
}

enum CategoryType {
  plant,
  animal,
  person,
}

extension CategoryTypeExtension on CategoryType {
  String get displayName {
    switch (this) {
      case CategoryType.plant:
        return '植物';
      case CategoryType.animal:
        return '动物';
      case CategoryType.person:
        return '人物';
    }
  }

  String get defaultIcon {
    switch (this) {
      case CategoryType.plant:
        return '🌱';
      case CategoryType.animal:
        return '🐾';
      case CategoryType.person:
        return '👤';
    }
  }
}
