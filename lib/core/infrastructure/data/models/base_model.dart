import 'dart:convert';

import '../../domain/entities/base_entity.dart';

/// Data model representing a basic resource containing an identifier
/// and a display name.
///
/// This model extends [BaseEntity] and provides JSON serialization
/// and deserialization for API communication.
class BaseModel<T> extends BaseEntity<T> {
  /// Creates a base model.
  const BaseModel({required super.id, required super.name});

  /// Creates a [BaseModel] from a JSON object.
  factory BaseModel.fromJson(Map<String, dynamic> json) =>
      BaseModel(id: json['id'], name: json['name'].trim());

  /// Creates a [BaseModel] from a domain [BaseEntity].
  factory BaseModel.fromEntity(BaseEntity entity) =>
      BaseModel(id: entity.id, name: entity.name);

  /// Converts this model into a JSON object.
  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  /// Converts this model into its corresponding domain entity.
  BaseEntity<T> toEntity() => BaseEntity<T>(id: id, name: name);

  @override
  String toString() => jsonEncode(toJson());
}
