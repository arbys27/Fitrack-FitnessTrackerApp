import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/fitness_widgets.dart';

class StepsScreen extends StatelessWidget {
  const StepsScreen({super.key, this.onNavigateToTab});

  final ValueChanged<int>? onNavigateToTab;

  @override
  Widget build(BuildContext context) => Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.surfaceColor, AppTheme.backgroundColor],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Consumer<StatsProvider>(
            builder: (context, statsProvider, _) {
              final today = statsProvider.todayStats;
              final steps = today?.steps ?? 0;
              final progress = (steps / 10000).clamp(0.0, 1.0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Step Tracker', style: Theme.of(context).textTheme.displaySmall),
                      IconButton(
                        onPressed: () => onNavigateToTab?.call(0),
                        icon: const Icon(Icons.home_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 180,
                              height: 180,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 14,
                                backgroundColor: AppTheme.borderColor,
                                valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                              ),
                            ),
                            Column(
                              children: [
                                Text('$steps', style: Theme.of(context).textTheme.displayMedium),
                                const SizedBox(height: 4),
                                Text('steps today', style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Goal: 10,000 steps', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(99),
                          backgroundColor: AppTheme.borderColor,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Daily Summary', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: statsProvider.recentStats.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = statsProvider.recentStats[index];
                        return SectionCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.date.month}/${item.date.day}/${item.date.year}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${item.steps} steps', style: Theme.of(context).textTheme.titleLarge),
                                ],
                              ),
                              Text(
                                item.isStepsGoalReached() ? 'Goal met' : 'In progress',
                                style: TextStyle(
                                  color: item.isStepsGoalReached()
                                      ? AppTheme.primaryColor
                                      : AppTheme.accentColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
}
