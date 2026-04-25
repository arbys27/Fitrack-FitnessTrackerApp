/// Workout model for storing workout exercise data
class Workout {

  Workout({
    required this.id,
    required this.exerciseName,
    required this.sets,
    required this.reps,
    this.weight,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.timestamp,
    required this.muscleGroup,
    required this.notes,
  });
  final String id;
  final String exerciseName;
  final int sets;
  final int reps;
  final double? weight; // in kg (optional for bodyweight exercises)
  final int durationMinutes;
  final int caloriesBurned;
  final DateTime timestamp;
  final String muscleGroup;
  final String notes;

  /// Create a copy with modified fields
  Workout copyWith({
    String? id,
    String? exerciseName,
    int? sets,
    int? reps,
    double? weight,
    int? durationMinutes,
    int? caloriesBurned,
    DateTime? timestamp,
    String? muscleGroup,
    String? notes,
  }) => Workout(
      id: id ?? this.id,
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      timestamp: timestamp ?? this.timestamp,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      notes: notes ?? this.notes,
    );
}
