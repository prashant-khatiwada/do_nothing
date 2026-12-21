import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/models/game_mode.dart';
import 'package:do_nothing/screens/session_screen.dart';
import 'package:do_nothing/screens/settings_screen.dart';
import 'package:do_nothing/screens/zen_points_info_screen.dart';
import 'package:do_nothing/services/background_sound_service.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/services/zen_coins_service.dart';
import 'package:do_nothing/theme/app_theme.dart';
import 'package:do_nothing/widgets/flat_button.dart';
import 'package:do_nothing/widgets/flat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GameMode _selectedMode = GameMode.stillness;

  Future<void> _startSession() async {
    StillnessStyle stillnessStyle = StillnessStyle.handsOff;

    if (_selectedMode == GameMode.stillness) {
      final picked = await showStillnessStylePicker(context);
      if (picked == null || !mounted) return;
      stillnessStyle = picked;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SessionScreen(
          mode: _selectedMode,
          stillnessStyle: stillnessStyle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coinsService = context.watch<ZenCoinsService>();
    final settings = context.watch<SettingsService>();

    return Scaffold(
      backgroundColor: AppTheme.darkPurple,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                // Top bar: Info & Settings icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Zen Points Guide',
                      icon: const Icon(
                        Icons.info_outline,
                        color: AppTheme.lightGray,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ZenPointsInfoScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Settings',
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: AppTheme.lightGray,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'DO NOTHING',
                  style: TextStyle(
                    color: AppTheme.yellow,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'BE HERE NOW',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 28),

                // Minimal Stats Card
                FlatCard(
                  color: AppTheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
                  borderRadius: 20,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ZenPointsInfoScreen(),
                      ),
                    );
                  },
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
                            coinsService.coins.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppTheme.yellow,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              fontFeatures: [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Zen Points',
                            style: TextStyle(
                              color: AppTheme.lightGray,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.help_outline,
                            color: AppTheme.lightGray,
                            size: 14,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Day ${coinsService.currentCycleDay} of 21-Day Habit',
                        style: TextStyle(
                          color: AppTheme.yellow.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Divider(
                        color: AppTheme.lightGray.withValues(alpha: 0.25),
                        height: 1,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildMiniStat(
                            'Best Time',
                            coinsService.formatDuration(
                              coinsService.bestSessionSeconds,
                            ),
                          ),
                          _buildMiniStat(
                            'Sessions',
                            '${coinsService.totalSessions}',
                          ),
                          _buildMiniStat(
                            'Lifetime',
                            coinsService.lifetime.toStringAsFixed(0),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // 3-tab mode switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: GameMode.values
                        .map((mode) => Expanded(child: _buildTab(mode)))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _selectedMode.subtitle,
                  style: const TextStyle(
                    color: AppTheme.lightGray,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FlatButton(
                  label: 'Begin ${_selectedMode.displayName}',
                  onPressed: _startSession,
                  isPrimary: true,
                  width: double.infinity,
                ),

                // Ambient sound picker (Meditation tab only)
                if (_selectedMode == GameMode.meditation) ...[
                  const SizedBox(height: 24),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.5,
                    children: BackgroundSoundService.availableSounds.map((
                      sound,
                    ) {
                      final selected =
                          settings.selectedAmbientSound == sound.id;
                      return ChoiceChip(
                        label: Center(
                          child: Text(
                            '${sound.emoji} ${sound.name}',
                            style: TextStyle(
                              color: selected
                                  ? AppTheme.darkPurple
                                  : AppTheme.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppTheme.yellow,
                        backgroundColor: AppTheme.surface,
                        padding: EdgeInsets.zero,
                        side: BorderSide(
                          color: selected
                              ? AppTheme.yellow
                              : AppTheme.lightGray.withValues(alpha: 0.25),
                        ),
                        onSelected: (_) {
                          settings.setSelectedAmbientSound(sound.id);
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    ),
   ),
  );
}

  Widget _buildTab(GameMode mode) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          mode.displayName,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppTheme.darkPurple : AppTheme.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppTheme.lightGray, fontSize: 11),
        ),
      ],
    );
  }
}
