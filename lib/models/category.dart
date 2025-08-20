import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

@JsonSerializable()
class Category {
  final String id;
  final String name;
  final String? description;
  @JsonKey(fromJson: _colorFromJson, toJson: _colorToJson)
  final Color color;
  final String? icon;
  @JsonKey(name: 'is_default')
  final bool isDefault;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const Category({
    required this.id,
    required this.name,
    this.description,
    required this.color,
    this.icon,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryToJson(this);

  Category copyWith({
    String? id,
    String? name,
    String? description,
    Color? color,
    String? icon,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  static Color _colorFromJson(int colorValue) => Color(colorValue);
  static int _colorToJson(Color color) => color.r.toInt() << 16 | color.g.toInt() << 8 | color.b.toInt() | (color.a.toInt() << 24);

  @override
  String toString() => 'Category(name: $name, color: $color)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.id == id &&
        other.name == name &&
        other.color == color;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ color.hashCode;
  }
}

// Default categories
class DefaultCategories {
  static List<Category> get values => [
    Category(
      id: 'mobile-app',
      name: 'Mobile App',
      description: 'Mobile application ideas',
      color: Color(0xFF3B82F6),
      icon: 'phone_android',
      isDefault: true,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 1),
    ),
    Category(
      id: 'web-app',
      name: 'Web App',
      description: 'Web application ideas',
      color: Color(0xFF10B981),
      icon: 'web',
      isDefault: true,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 1),
    ),
    Category(
      id: 'business',
      name: 'Business',
      description: 'Business and startup ideas',
      color: Color(0xFFF59E0B),
      icon: 'business',
      isDefault: true,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 1),
    ),
    Category(
      id: 'productivity',
      name: 'Productivity',
      description: 'Productivity and workflow ideas',
      color: Color(0xFF8B5CF6),
      icon: 'productivity_up',
      isDefault: true,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 1),
    ),
    Category(
      id: 'ai-ml',
      name: 'AI/ML',
      description: 'Artificial Intelligence and Machine Learning ideas',
      color: Color(0xFFEC4899),
      icon: 'psychology',
      isDefault: true,
      createdAt: DateTime.utc(2024, 1, 1),
      updatedAt: DateTime.utc(2024, 1, 1),
    ),
  ];
}