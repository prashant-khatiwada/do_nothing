import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/services/zen_coins_service.dart';
import 'package:do_nothing/theme/app_theme.dart';
import 'package:do_nothing/widgets/flat_card.dart';

class ZenPointsInfoScreen extends StatelessWidget {
  const ZenPointsInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coinsService = context.watch<ZenCoinsService>();

    final qaItems = [
      (
        'What are Zen Points?',
        'Zen Points track your mindfulness journey, measuring your dedication and time spent in stillness, breath, and meditation sessions.'
      ),
      (
        'The 21-Day Habit Cycle',
        'Psychology shows it takes 21 days to form a new habit. Your Zen Points reset every 21 days to start a fresh habit-building cycle, while your lifetime stats remain permanently saved.'
      ),
      (
        'Can Zen Points be converted to fiat or cryptocurrency?',
        'No. Zen Points are purely virtual in-app wellness points with no monetary, commercial, or cryptocurrency value.'
      ),
      (
        'How do you collect Zen Points?',
        'You collect Zen Points simply by completing stillness sessions, guided breathing exercises, and meditation sessions.'
      ),
      (
        'Data Privacy & Sincerity',
        'No data, audio, or telemetry is ever collected, stored, or transmitted. The app operates entirely on your device and relies on your personal sincerity and mindfulness.'
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.darkPurple,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: AppTheme.systemOverlayStyle,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Zen Points Guide',
          style: TextStyle(
            color: AppTheme.yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cycle Progress Card
                  FlatCard(
                    color: AppTheme.surface,
                    padding: const EdgeInsets.all(20),
                    borderRadius: 20,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.spa,
                              color: AppTheme.yellow,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Day ${coinsService.currentCycleDay} of 21',
                              style: const TextStyle(
                                color: AppTheme.yellow,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Current Habit Cycle Progress',
                          style: TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (coinsService.currentCycleDay / 21)
                                .clamp(0.0, 1.0),
                            backgroundColor: AppTheme.darkGray,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.yellow,
                            ),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${coinsService.daysRemaining} days remaining in this cycle',
                          style: const TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      color: AppTheme.yellow,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...qaItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: FlatCard(
                        color: AppTheme.surface,
                        padding: const EdgeInsets.all(18),
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              style: const TextStyle(
                                color: AppTheme.yellow,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.$2,
                              style: const TextStyle(
                                color: AppTheme.lightGray,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
