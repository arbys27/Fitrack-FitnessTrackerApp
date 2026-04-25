import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../themes/app_theme.dart';
import '../widgets/fitness_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
          child: Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              final user = authProvider.currentUser;
              final height = user?.height ?? 175;
              final weight = user?.weight ?? 70;
              final bmi = weight / ((height / 100) * (height / 100));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 20),
                  SectionCard(
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 34,
                          backgroundColor: AppTheme.primaryColor,
                          child: Icon(Icons.person, size: 34, color: Colors.black),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user?.name ?? 'FitTrack User', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text(user?.email ?? 'user@example.com'),
                              const SizedBox(height: 4),
                              Text('Height: ${height.toStringAsFixed(0)} cm'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          title: 'Weight',
                          value: '${weight.toStringAsFixed(1)} kg',
                          icon: Icons.monitor_weight_rounded,
                          iconColor: AppTheme.accentColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          title: 'BMI',
                          value: bmi.toStringAsFixed(1),
                          icon: Icons.health_and_safety_rounded,
                          iconColor: AppTheme.primaryColor,
                          subtitle: bmi < 18.5
                              ? 'Underweight'
                              : bmi < 25
                                  ? 'Normal'
                                  : bmi < 30
                                      ? 'Overweight'
                                      : 'Obese',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('User info', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text('Age: ${user?.age ?? 25}'),
                        Text('Gender: ${user?.gender ?? 'Female'}'),
                        Text('BMI Category: ${bmi < 18.5 ? 'Underweight' : bmi < 25 ? 'Normal' : bmi < 30 ? 'Overweight' : 'Obese'}'),
                      ],
                    ),
                  ),
                  const Spacer(),
                  PrimaryActionButton(
                    label: 'Logout',
                    icon: Icons.logout_rounded,
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Logout'),
                          content: const Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Logout'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await authProvider.logout();
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
}
