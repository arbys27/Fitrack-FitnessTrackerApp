import '../models/daily_stats_model.dart';
import 'package:uuid/uuid.dart';

/// Statistics service for managing daily stats
/// Uses in-memory storage (mock)
/// TODO: Replace with database or API
class StatsService {
  static const uuid = Uuid();
  
  /// Mock daily stats data
  final List<DailyStats> _stats = [
    DailyStats(
      id: 's1',
      date: DateTime.now(),
      steps: 7450,
      caloriesBurned: 450,
      heartRate: 72,
      waterIntake: 2.5,
      workoutCount: 1,
      totalWorkoutDuration: 30,
    ),
    DailyStats(
      id: 's2',
      date: DateTime.now().subtract(const Duration(days: 1)),
      steps: 9230,
      caloriesBurned: 520,
      heartRate: 68,
      waterIntake: 3,
      workoutCount: 2,
      totalWorkoutDuration: 45,
    ),
    DailyStats(
      id: 's3',
      date: DateTime.now().subtract(const Duration(days: 2)),
      steps: 8100,
      caloriesBurned: 380,
      heartRate: 75,
      waterIntake: 2.2,
      workoutCount: 1,
      totalWorkoutDuration: 25,
    ),
  ];

  /// Get stats for today
  Future<DailyStats?> getTodayStats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final now = DateTime.now();
    try {
      return _stats.firstWhere((s) => s.date.year == now.year &&
            s.date.month == now.month &&
            s.date.day == now.day);
    } catch (e) {
      return null;
    }
  }

  /// Get stats for a specific date
  Future<DailyStats?> getStatsByDate(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    try {
      return _stats.firstWhere((s) => s.date.year == date.year &&
            s.date.month == date.month &&
            s.date.day == date.day);
    } catch (e) {
      return null;
    }
  }

  /// Get stats for last N days
  Future<List<DailyStats>> getRecentStats({int days = 7}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _stats.where((s) => s.date.isAfter(cutoffDate)).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Update today's stats
  Future<DailyStats> updateTodayStats(DailyStats updatedStats) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final now = DateTime.now();
    final index = _stats.indexWhere((s) => s.date.year == now.year &&
          s.date.month == now.month &&
          s.date.day == now.day);

    if (index != -1) {
      _stats[index] = updatedStats;
      return _stats[index];
    } else {
      // Create new stats for today
      final newStats = DailyStats(
        id: uuid.v4(),
        date: DateTime.now(),
        steps: updatedStats.steps,
        caloriesBurned: updatedStats.caloriesBurned,
        heartRate: updatedStats.heartRate,
        waterIntake: updatedStats.waterIntake,
        workoutCount: updatedStats.workoutCount,
        totalWorkoutDuration: updatedStats.totalWorkoutDuration,
      );
      _stats.add(newStats);
      return newStats;
    }
  }

  /// Increment steps for today
  Future<DailyStats> incrementSteps(int steps) async {
    final todayStats = await getTodayStats();
    
    if (todayStats != null) {
      return updateTodayStats(
        todayStats.copyWith(steps: todayStats.steps + steps),
      );
    } else {
      return updateTodayStats(
        DailyStats(
          id: uuid.v4(),
          date: DateTime.now(),
          steps: steps,
          caloriesBurned: 0,
          heartRate: 0,
          waterIntake: 0,
          workoutCount: 0,
          totalWorkoutDuration: 0,
        ),
      );
    }
  }

  /// Get average steps for last N days
  Future<double> getAverageSteps({int days = 7}) async {
    final stats = await getRecentStats(days: days);
    if (stats.isEmpty) return 0;
    
    var totalSteps = stats.fold(0, (sum, s) => sum + s.steps);
    return totalSteps / stats.length;
  }

  /// Get total calories for last N days
  Future<int> getTotalCalories({int days = 7}) async {
    final stats = await getRecentStats(days: days);
    return stats.fold<int>(0, (sum, s) => sum + s.caloriesBurned);
  }

  /// Check if steps goal reached today
  Future<bool> isStepsGoalReachedToday({int goalSteps = 10000}) async {
    final todayStats = await getTodayStats();
    if (todayStats == null) return false;
    return todayStats.isStepsGoalReached(goalSteps: goalSteps);
  }
}
