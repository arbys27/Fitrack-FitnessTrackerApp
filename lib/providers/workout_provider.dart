import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../services/workout_service.dart';

/// Provider for workout state management
class WorkoutProvider extends ChangeNotifier {
  final WorkoutService _workoutService = WorkoutService();

  List<Workout> _workouts = [];
  bool _isLoading = false;
  String? _error;

  List<Workout> get workouts => _workouts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize by loading workouts
  Future<void> initialize() async {
    await fetchWorkouts();
  }

  /// Fetch all workouts
  Future<void> fetchWorkouts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _workouts = await _workoutService.getAllWorkouts();
    } catch (e) {
      _error = 'Failed to load workouts: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get workouts for specific date
  Future<List<Workout>> getWorkoutsByDate(DateTime date) async {
    try {
      return await _workoutService.getWorkoutsByDate(date);
    } catch (e) {
      _error = 'Failed to fetch workouts for date: ${e.toString()}';
      return [];
    }
  }

  /// Get recent workouts
  Future<List<Workout>> getRecentWorkouts({int days = 7}) async {
    try {
      return await _workoutService.getRecentWorkouts(days: days);
    } catch (e) {
      _error = 'Failed to fetch recent workouts: ${e.toString()}';
      return [];
    }
  }

  /// Add new workout
  Future<bool> addWorkout(Workout workout) async {
    try {
      final newWorkout = await _workoutService.addWorkout(workout);
      _workouts.add(newWorkout);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add workout: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update workout
  Future<bool> updateWorkout(Workout workout) async {
    try {
      final success = await _workoutService.updateWorkout(workout);
      if (success) {
        final index = _workouts.indexWhere((w) => w.id == workout.id);
        if (index != -1) {
          _workouts[index] = workout;
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to update workout: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Delete workout
  Future<bool> deleteWorkout(String workoutId) async {
    try {
      final success = await _workoutService.deleteWorkout(workoutId);
      if (success) {
        _workouts.removeWhere((w) => w.id == workoutId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete workout: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Get total calories for a date
  Future<int> getTotalCaloriesByDate(DateTime date) async {
    try {
      return await _workoutService.getTotalCaloriesByDate(date);
    } catch (e) {
      return 0;
    }
  }

  /// Get average workout duration
  Future<double> getAverageWorkoutDuration({int days = 7}) async {
    try {
      return await _workoutService.getAverageWorkoutDuration(days: days);
    } catch (e) {
      return 0;
    }
  }
}
