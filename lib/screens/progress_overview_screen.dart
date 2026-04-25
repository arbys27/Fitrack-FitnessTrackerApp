import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/fitness_widgets.dart';

class ProgressOverviewScreen extends StatelessWidget {
  const ProgressOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Container(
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
                  final stats = statsProvider.recentStats;
                  final lastSeven = stats.take(7).toList();
                  final averageSteps = lastSeven.isEmpty
                      ? 0
                      : lastSeven.fold<int>(0, (sum, item) => sum + item.steps) / lastSeven.length;
                  final totalCalories = lastSeven.fold<int>(0, (sum, item) => sum + item.caloriesBurned);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Progress', style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(height: 12),
                      TabBar(
                        labelColor: AppTheme.primaryColor,
                        unselectedLabelColor: Colors.white70,
                        indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppTheme.primaryColor.withOpacity(0.15),
                        ),
                        tabs: const [
                          Tab(text: 'Overview'),
                          Tab(text: 'Workouts'),
                          Tab(text: 'Weight'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // Overview Tab
                            SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: MetricCard(
                                          title: 'Weekly Avg Steps',
                                          value: averageSteps.toStringAsFixed(0),
                                          icon: Icons.timeline_rounded,
                                          iconColor: AppTheme.primaryColor,
                                          subtitle: 'Based on local mock data',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: MetricCard(
                                          title: 'Calories',
                                          value: '$totalCalories kcal',
                                          icon: Icons.local_fire_department_rounded,
                                          iconColor: AppTheme.accentColor,
                                          subtitle: 'Burned this week',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Text('Weekly Steps', style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 12),
                                  SectionCard(
                                    child: SizedBox(
                                      height: 180,
                                      child: lastSeven.isEmpty
                                          ? const Center(child: Text('No weekly data yet.'))
                                          : Row(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: lastSeven.map((item) {
                                                final barHeight = (item.steps / 10000 * 140).clamp(8.0, 140.0);
                                                return Expanded(
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        Container(
                                                          height: barHeight,
                                                          width: 16,
                                                          decoration: BoxDecoration(
                                                            color: AppTheme.primaryColor,
                                                            borderRadius: BorderRadius.circular(6),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 6),
                                                        Text(
                                                          '${item.date.month}/${item.date.day}',
                                                          style: Theme.of(context).textTheme.bodySmall,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  SectionCard(
                                    child: Row(
                                      children: const [
                                        Icon(Icons.emoji_events, color: Colors.amber, size: 32),
                                        SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            'Remember\nProgress takes time. Stay Consistent!',
                                            style: TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Workouts Tab
                            Center(
                              child: Text('Workout progress graph coming soon!', style: Theme.of(context).textTheme.bodyMedium),
                            ),
                            // Weight Tab
                            Center(
                              child: Text('Weight progress graph coming soon!', style: Theme.of(context).textTheme.bodyMedium),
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
        ),
      );
}
