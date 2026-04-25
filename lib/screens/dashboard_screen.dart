import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/fitness_widgets.dart';
import '../themes/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onNavigateToTab});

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Consumer2<StatsProvider, AuthProvider>(
            builder: (context, statsProvider, authProvider, _) {
              final user = authProvider.currentUser;
              final today = statsProvider.todayStats;
              final steps = today?.steps ?? 7450;
              final calories = today?.caloriesBurned ?? 450;
              final water = today?.waterIntake ?? 2.5;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FitTrack',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Good morning, ${user?.name ?? 'Athlete'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.primaryColor,
                        child: Icon(Icons.fitness_center, color: Colors.black),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          title: 'Today\'s Steps',
                          value: '$steps',
                          subtitle: 'Goal: 10,000 steps',
                          icon: Icons.directions_walk_rounded,
                          iconColor: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          title: 'Calories',
                          value: '$calories kcal',
                          subtitle: 'Burned today',
                          icon: Icons.local_fire_department_rounded,
                          iconColor: AppTheme.accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          title: 'Water',
                          value: '${water.toStringAsFixed(1)} L',
                          subtitle: 'Hydration today',
                          icon: Icons.water_drop_rounded,
                          iconColor: Colors.lightBlueAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          title: 'Workouts',
                          value: '${statsProvider.todayStats?.workoutCount ?? 1}',
                          subtitle: 'Sessions today',
                          icon: Icons.sports_gymnastics_rounded,
                          iconColor: Colors.purpleAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            ActionChip(
                              label: const Text('Track Steps'),
                              onPressed: () => onNavigateToTab?.call(1),
                            ),
                            ActionChip(
                              label: const Text('Add Workout'),
                              onPressed: () => onNavigateToTab?.call(2),
                            ),
                            ActionChip(
                              label: const Text('Set Goals'),
                              onPressed: () => onNavigateToTab?.call(4),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Today\'s Progress', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: (steps / 10000).clamp(0.0, 1.0),
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(99),
                          backgroundColor: AppTheme.borderColor,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$steps / 10000 steps completed',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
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
