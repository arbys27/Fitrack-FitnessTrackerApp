import '../models/goal_model.dart';
import 'package:uuid/uuid.dart';

/// Goal service for managing fitness goals
/// Uses in-memory storage (mock)
/// TODO: Replace with database or API
class GoalService {
  static const uuid = Uuid();
  
  /// Mock goals - in real app, from database
  final List<Goal> _goals = [
    Goal(
      id: 'g1',
      goalType: 'steps',
      targetValue: 10000,
      currentValue: 7450,
      unit: 'steps',
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      targetDate: DateTime.now().add(const Duration(days: 30)),
      isCompleted: false,
      category: 'daily',
    ),
    Goal(
      id: 'g2',
      goalType: 'weight',
      targetValue: 65,
      currentValue: 70,
      unit: 'kg',
      startDate: DateTime.now().subtract(const Duration(days: 60)),
      targetDate: DateTime.now().add(const Duration(days: 60)),
      isCompleted: false,
      category: 'monthly',
    ),
  ];

  /// Get all goals
  Future<List<Goal>> getAllGoals() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _goals;
  }

  /// Get goals by category
  Future<List<Goal>> getGoalsByCategory(String category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _goals.where((g) => g.category == category).toList();
  }

  /// Get active goals
  Future<List<Goal>> getActiveGoals() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _goals.where((g) => !g.isCompleted).toList();
  }

  /// Add a new goal
  Future<Goal> addGoal(Goal goal) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final newGoal = Goal(
      id: uuid.v4(),
      goalType: goal.goalType,
      targetValue: goal.targetValue,
      currentValue: goal.currentValue,
      unit: goal.unit,
      startDate: goal.startDate,
      targetDate: goal.targetDate,
      isCompleted: goal.isCompleted,
      category: goal.category,
    );
    
    _goals.add(newGoal);
    return newGoal;
  }

  /// Update a goal
  Future<bool> updateGoal(Goal goal) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _goals[index] = goal;
      return true;
    }
    return false;
  }

  /// Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newValue) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      final goal = _goals[index];
      _goals[index] = goal.copyWith(
        currentValue: newValue,
        isCompleted: newValue >= goal.targetValue,
      );
      return true;
    }
    return false;
  }

  /// Delete a goal
  Future<bool> deleteGoal(String goalId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _goals.indexWhere((g) => g.id == goalId);
    if (index != -1) {
      _goals.removeAt(index);
      return true;
    }
    return false;
  }

  /// Get completed goals count
  Future<int> getCompletedGoalsCount() async {
    final goals = await getAllGoals();
    return goals.where((g) => g.isCompleted).length;
  }
}
