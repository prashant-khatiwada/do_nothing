import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/theme/app_theme.dart';

class GameOverScreen extends StatelessWidget {
  final String reason;
  final Duration sessionDuration;
  final double coinsEarned;
  final bool isCompleted;
  final bool isNewBest;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const GameOverScreen({
    super.key,
    required this.reason,
    required this.sessionDuration,
    required this.coinsEarned,
    this.isCompleted = false,
    this.isNewBest = false,
    required this.onRetry,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isCompleted ? AppTheme.success : AppTheme.yellow;
    final settings = context.read<SettingsService>();

    return Scaffold(
      backgroundColor: AppTheme.darkPurple,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isCompleted ? '✨' : '😔',
                  style: const TextStyle(fontSize: 72),
                ),
                const SizedBox(height: 20),
                Text(
                  isCompleted ? 'SESSION COMPLETE' : 'SESSION ENDED',
                  style: TextStyle(
                    color: accent,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                if (isNewBest) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.yellow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'NEW BEST TIME',
                      style: TextStyle(
                        color: AppTheme.darkPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  reason,
                  style: const TextStyle(
                    color: AppTheme.lightGray,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildStatRow(
                        'Session Time',
                        _formatDuration(sessionDuration),
                      ),
                      const SizedBox(height: 12),
                      _buildStatRow(
                        'Zen Points',
                        '+${coinsEarned.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        label: 'Done',
                        icon: Icons.home_outlined,
                        isPrimary: false,
                        onTap: () {
                          if (settings.hapticEnabled) {
                            HapticFeedback.lightImpact();
                          }
                          onHome();
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildActionButton(
                        label: 'Again',
                        icon: Icons.refresh,
                        isPrimary: true,
                        onTap: () {
                          if (settings.hapticEnabled) {
                            HapticFeedback.lightImpact();
                          }
                          onRetry();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.white, fontSize: 16),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.yellow,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isPrimary ? AppTheme.yellow : AppTheme.lightPurple,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.yellow,
            width: isPrimary ? 0 : 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isPrimary ? AppTheme.darkPurple : AppTheme.yellow,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isPrimary ? AppTheme.darkPurple : AppTheme.yellow,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    if (duration.inHours > 0) {
      return '${duration.inHours}:${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}';
    }
    return '${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}';
  }
}
