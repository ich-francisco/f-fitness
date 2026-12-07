import 'package:equatable/equatable.dart';

/// Item do catálogo de exercícios (coleção `exercise` no Firestore).
class Exercise extends Equatable {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.muscle,
  });

  final String id;
  final String name;
  final String muscleGroup;
  final String muscle;

  @override
  List<Object?> get props => [id, name, muscleGroup, muscle];
}
