/// Goal model for fitness goals
class Goal { // 'daily', 'weekly', 'monthly'

  Goal({
    required this.id,
    required this.goalType,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.startDate,
    required this.targetDate,
    required this.isCompleted,
    required this.category,
  });
  final String id;
  final String goalType; // 'steps', 'weight', 'calories', 'workout'
  final double targetValue;
  final double currentValue;
  final String unit; // 'steps', 'kg', 'kcal', etc.
  final DateTime startDate;
  final DateTime targetDate;
  final bool isCompleted;
  final String category;

  /// Calculate progress percentage
  double getProgress() {
    if (targetValue == 0) return 0;
    var progress = (currentValue / targetValue) * 100;
    return progress > 100 ? 100 : progress;
  }

  /// Check if goal is on track
  bool isOnTrack() {
    var now = DateTime.now();
    var totalDuration = targetDate.difference(startDate);
    var elapsedDuration = now.difference(startDate);
    
    if (elapsedDuration.inSeconds <= 0) return true;
    
    var expectedProgress = (elapsedDuration.inSeconds / totalDuration.inSeconds) * 100;
    return getProgress() >= expectedProgress;
  }

  /// Create a copy with modified fields
  Goal copyWith({
    String? id,
    String? goalType,
    double? targetValue,
    double? currentValue,
    String? unit,
    DateTime? startDate,
    DateTime? targetDate,
    bool? isCompleted,
    String? category,
  }) => Goal(
      id: id ?? this.id,
      goalType: goalType ?? this.goalType,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
    );
}
