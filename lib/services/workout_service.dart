import '../models/workout_model.dart';
import 'package:uuid/uuid.dart';

/// Workout service for managing workouts
/// Uses in-memory storage (mock)
/// TODO: Replace with database or API calls
class WorkoutService {
  static const uuid = Uuid();
  
  /// Mock workout data - in real app, this would be from database or API
  final List<Workout> _workouts = [
    Workout(
      id: 'w1',
      exerciseName: 'Bench Press',
      sets: 4,
      reps: 10,
      weight: 80,
      durationMinutes: 15,
      caloriesBurned: 150,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      muscleGroup: 'Chest',
      notes: 'Good form, felt strong',
    ),
    Workout(
      id: 'w2',
      exerciseName: 'Squats',
      sets: 3,
      reps: 12,
      weight: 100,
      durationMinutes: 20,
      caloriesBurned: 200,
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      muscleGroup: 'Legs',
      notes: 'Deep squats',
    ),
  ];

  /// Get all workouts
  Future<List<Workout>> getAllWorkouts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _workouts;
  }

  /// Get workouts for a specific date
  Future<List<Workout>> getWorkoutsByDate(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _workouts.where((w) => w.timestamp.year == date.year &&
          w.timestamp.month == date.month &&
          w.timestamp.day == date.day).toList();
  }

  /// Get recent workouts (last N days)
  Future<List<Workout>> getRecentWorkouts({int days = 7}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _workouts.where((w) => w.timestamp.isAfter(cutoffDate)).toList();
  }

  /// Add a new workout
  /// TODO: Add validation and error handling
  Future<Workout> addWorkout(Workout workout) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final newWorkout = Workout(
      id: uuid.v4(),
      exerciseName: workout.exerciseName,
      sets: workout.sets,
      reps: workout.reps,
      weight: workout.weight,
      durationMinutes: workout.durationMinutes,
      caloriesBurned: workout.caloriesBurned,
      timestamp: DateTime.now(),
      muscleGroup: workout.muscleGroup,
      notes: workout.notes,
    );
    
    _workouts.add(newWorkout);
    return newWorkout;
  }

  /// Update an existing workout
  /// TODO: Add validation
  Future<bool> updateWorkout(Workout workout) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index != -1) {
      _workouts[index] = workout;
      return true;
    }
    return false;
  }

  /// Delete a workout
  Future<bool> deleteWorkout(String workoutId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _workouts.indexWhere((w) => w.id == workoutId);
    if (index != -1) {
      _workouts.removeAt(index);
      return true;
    }
    return false;
  }

  /// Get total calories burned for a date
  Future<int> getTotalCaloriesByDate(DateTime date) async {
    final workouts = await getWorkoutsByDate(date);
    return workouts.fold<int>(0, (sum, w) => sum + w.caloriesBurned);
  }

  /// Get average workout duration (days)
  Future<double> getAverageWorkoutDuration({int days = 7}) async {
    final workouts = await getRecentWorkouts(days: days);
    if (workouts.isEmpty) return 0;
    
    var totalDuration = workouts.fold<int>(0, (sum, w) => sum + w.durationMinutes);
    return totalDuration / workouts.length;
  }
}
