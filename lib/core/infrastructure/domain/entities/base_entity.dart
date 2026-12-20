import 'package:equatable/equatable.dart';

/// A minimal identifiable domain entity: an [id] of type [T] plus a [name].
///
/// Serves as the shared base/shape for simple lookup-style entities. Uses
/// [Equatable] so instances compare by value.
class BaseEntity<T> extends Equatable {
  /// The entity's identifier.
  final T id;

  /// The entity's display name.
  final String name;

  const BaseEntity({required this.id, required this.name});

  BaseEntity copyWith({T? id, String? name}) =>
      BaseEntity(id: id ?? this.id, name: name ?? this.name);

  @override
  List<Object?> get props => [id, name];
}

// class BaseEntity extends Equatable {
//   final int id;
//   final String name;
//
//   const BaseEntity({
//     required this.id,
//     required this.name,
//   });
//
//   BaseEntity copyWith({
//     int? id,
//     String? name,
//   }) =>
//       BaseEntity(
//         id: id ?? this.id,
//         name: name ?? this.name,
//       );
//
//   @override
//   List<Object?> get props => [id, name];
// }
