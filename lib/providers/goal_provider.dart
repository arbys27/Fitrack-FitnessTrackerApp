import 'package:flutter/material.dart';
import '../models/goal_model.dart';
import '../services/goal_service.dart';

/// Provider for goal state management
class GoalProvider extends ChangeNotifier {
  final GoalService _goalService = GoalService();

  List<Goal> _goals = [];
  bool _isLoading = false;
  String? _error;

  List<Goal> get goals => _goals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize by loading goals
  Future<void> initialize() async {
    await fetchGoals();
  }

  /// Fetch all goals
  Future<void> fetchGoals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _goals = await _goalService.getAllGoals();
    } catch (e) {
      _error = 'Failed to load goals: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get goals by category
  Future<List<Goal>> getGoalsByCategory(String category) async {
    try {
      return await _goalService.getGoalsByCategory(category);
    } catch (e) {
      _error = 'Failed to fetch goals: ${e.toString()}';
      return [];
    }
  }

  /// Get active goals
  Future<List<Goal>> getActiveGoals() async {
    try {
      return await _goalService.getActiveGoals();
    } catch (e) {
      _error = 'Failed to fetch active goals: ${e.toString()}';
      return [];
    }
  }

  /// Add new goal
  Future<bool> addGoal(Goal goal) async {
    try {
      final newGoal = await _goalService.addGoal(goal);
      _goals.add(newGoal);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add goal: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update goal
  Future<bool> updateGoal(Goal goal) async {
    try {
      final success = await _goalService.updateGoal(goal);
      if (success) {
        final index = _goals.indexWhere((g) => g.id == goal.id);
        if (index != -1) {
          _goals[index] = goal;
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to update goal: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newValue) async {
    try {
      final success = await _goalService.updateGoalProgress(goalId, newValue);
      if (success) {
        final index = _goals.indexWhere((g) => g.id == goalId);
        if (index != -1) {
          _goals[index] = _goals[index].copyWith(currentValue: newValue);
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to update progress: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Delete goal
  Future<bool> deleteGoal(String goalId) async {
    try {
      final success = await _goalService.deleteGoal(goalId);
      if (success) {
        _goals.removeWhere((g) => g.id == goalId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = 'Failed to delete goal: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Get completed goals count
  Future<int> getCompletedGoalsCount() async {
    try {
      return await _goalService.getCompletedGoalsCount();
    } catch (e) {
      return 0;
    }
  }
}
