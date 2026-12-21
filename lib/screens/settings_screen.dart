import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/services/notifications_service.dart';
import 'package:do_nothing/services/permissions_service.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/theme/app_theme.dart';
import 'package:do_nothing/utils/permission_helper.dart';
import 'package:do_nothing/widgets/flat_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();

    return Scaffold(
      backgroundColor: AppTheme.darkPurple,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: AppTheme.systemOverlayStyle,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: AppTheme.yellow,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            _buildSectionTitle('Stillness & Breath'),
            const SizedBox(height: 12),
            FlatCard(
              child: Column(
                children: [
                  _buildSlider(
                    label: 'Motion Sensitivity',
                    subtitle: 'Lower = stricter',
                    value: settings.motionSensitivity,
                    min: 0.1,
                    max: 1.0,
                    onChanged: settings.setMotionSensitivity,
                  ),
                  const Divider(color: AppTheme.darkGray, height: 28),
                  _buildSwitch(
                    label: 'Sound Detection (Stillness)',
                    subtitle: 'Use mic to detect noise in Stillness mode',
                    value: settings.soundDetectionEnabled,
                    onChanged: (value) async {
                      if (value) {
                        final permissionsService = PermissionsService();
                        final granted = await permissionsService.isMicrophoneGranted();
                        if (!context.mounted) return;
                        if (!granted) {
                          final proceed = await PermissionHelper.showRationaleDialog(
                            context,
                            title: 'Microphone Access Required',
                            message: 'Do Nothing uses the microphone solely during Stillness mode to detect ambient noise. Audio is never recorded or transmitted.',
                          );
                          if (!proceed) return;
                          if (!context.mounted) return;

                          final result = await permissionsService.requestMicrophonePermission();
                          if (result.isLeft()) {
                            if (context.mounted) {
                              await PermissionHelper.showOpenSettingsDialog(
                                context,
                                title: 'Permission Required',
                                message: 'Microphone access is required for sound detection. Please enable it in Settings.',
                              );
                            }
                            return;
                          }
                        }
                      }
                      settings.setSoundDetectionEnabled(value);
                    },
                  ),
                  if (settings.soundDetectionEnabled) ...[
                    const SizedBox(height: 16),
                    _buildSlider(
                      label: 'Sound Sensitivity',
                      subtitle: 'Lower dB = stricter',
                      value: settings.soundSensitivity,
                      min: -60.0,
                      max: -20.0,
                      onChanged: settings.setSoundSensitivity,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),

            _buildSectionTitle('Meditation'),
            const SizedBox(height: 12),
            FlatCard(
              child: _buildSlider(
                label: 'Ambient Volume',
                subtitle: 'Default volume for Meditation soundscapes',
                value: settings.backgroundSoundVolume,
                min: 0.0,
                max: 1.0,
                onChanged: settings.setBackgroundSoundVolume,
              ),
            ),
            const SizedBox(height: 28),

            _buildSectionTitle('General'),
            const SizedBox(height: 12),
            FlatCard(
              child: Column(
                children: [
                  _buildSwitch(
                    label: 'Haptic Feedback',
                    subtitle: 'Subtle vibration on start and end',
                    value: settings.hapticEnabled,
                    onChanged: settings.setHapticEnabled,
                  ),
                  const Divider(color: AppTheme.darkGray, height: 28),
                  _buildSwitch(
                    label: 'Daily Reminder',
                    subtitle: 'One gentle daily nudge to pause',
                    value: settings.dailyReminderEnabled,
                    onChanged: (value) async {
                      if (value) {
                        final proceed = await PermissionHelper.showRationaleDialog(
                          context,
                          title: 'Enable Notifications',
                          message: 'Receive one gentle daily reminder to pause, breathe, and take a moment of stillness.',
                        );
                        if (!proceed) return;
                        if (!context.mounted) return;

                        final perm = await NotificationsService.requestPermissions();
                        if (perm.isLeft()) {
                          if (context.mounted) {
                            await PermissionHelper.showOpenSettingsDialog(
                              context,
                              title: 'Notification Permission Denied',
                              message: 'Please enable notifications in Settings to receive daily reminders.',
                            );
                          }
                          return;
                        }
                        await settings.setDailyReminderEnabled(true);
                        await NotificationsService.scheduleDailyReminder(
                          hour: settings.dailyReminderHour,
                          minute: settings.dailyReminderMinute,
                        );
                      } else {
                        await settings.setDailyReminderEnabled(false);
                        await NotificationsService.cancelDailyReminder();
                      }
                    },
                  ),
                  if (settings.dailyReminderEnabled) ...[
                    const SizedBox(height: 14),
                    _buildTimePicker(
                      context,
                      TimeOfDay(
                        hour: settings.dailyReminderHour,
                        minute: settings.dailyReminderMinute,
                      ),
                      (time) async {
                        await settings.setDailyReminderTime(
                          time.hour,
                          time.minute,
                        );
                        await NotificationsService.scheduleDailyReminder(
                          hour: time.hour,
                          minute: time.minute,
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),

            _buildSectionTitle('About'),
            const SizedBox(height: 12),
            FlatCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.info_outline,
                  color: AppTheme.yellow,
                ),
                title: const Text(
                  'Credits & Licenses',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Ambient sounds, creators, and plugins',
                  style: TextStyle(
                    color: AppTheme.lightGray,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppTheme.lightGray,
                ),
                onTap: () => _showAboutSheet(context),
              ),
            ),
            const SizedBox(height: 32),
            const Center(
              child: Text(
                'नेपाली 🇳🇵हो नि',
                style: TextStyle(
                  color: AppTheme.lightGray,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
   ),
  );
}

  void _showAboutSheet(BuildContext context) {
    const soundCredits = [
      ('🌊 Ocean Waves', 'Dsw4 (Wikimedia Commons)', 'Public Domain'),
      ('🌧️ Rain', 'barkenov (Freesound)', 'CC0 • Public Domain'),
      ('🌲 Forest Night', 'Goldenboy76 (Freesound)', 'CC0 • Public Domain'),
      ('🔥 Fireplace', 'inchadney (Freesound)', 'CC0 • Public Domain'),
      ('🍃 Gentle Wind', 'felix.blume (Freesound)', 'CC0 • Public Domain'),
      ('💧 Stream', 'mystiscool (Freesound)', 'CC BY'),
      ('⛈️ Thunderstorm', 'RHumphries (Freesound)', 'CC BY'),
      ('🐦 Birds', 'Thimras (OpenGameArt)', 'CC0 • Public Domain'),
      ('🔔 Singing Bowl', 'JAMBATI eu (Wikimedia Commons)', 'CC BY 4.0'),
    ];

    const plugins = [
      ('audioplayers', 'Ambient sound playback'),
      ('sensors_plus', 'Accelerometer & gyroscope motion detection'),
      ('record', 'Optional microphone sound detection'),
      ('permission_handler', 'Microphone permission handling'),
      ('shared_preferences', 'Local settings & Zen Points storage'),
      ('flutter_local_notifications', 'Opt-in daily reminder notifications'),
      ('timezone', 'Local timezone scheduling for reminders'),
      ('provider', 'State management'),
      ('path_provider', 'Temporary file directory access'),
      ('logger', 'Debug logging'),
      ('dartz', 'Functional result types'),
      ('cupertino_icons', 'iOS-style icons'),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkPurple,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.darkGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Do Nothing',
                style: TextStyle(
                  color: AppTheme.yellow,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'inspired by an idea from nepa',
                style: TextStyle(color: AppTheme.lightGray, fontSize: 13),
              ),
              const SizedBox(height: 24),

              const Text(
                'Ambient Sounds & Creators',
                style: TextStyle(
                  color: AppTheme.yellow,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'All tracks are open-license (CC0 / Public Domain or CC BY) via Wikimedia Commons, Muges/ambientsounds, and Lightweight-Weather-and-Skies.',
                style: TextStyle(color: AppTheme.lightGray, fontSize: 12),
              ),
              const SizedBox(height: 12),
              ...soundCredits.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              style: const TextStyle(
                                color: AppTheme.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              item.$2,
                              style: const TextStyle(
                                color: AppTheme.lightGray,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.$3,
                          style: const TextStyle(
                            color: AppTheme.yellow,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Divider(color: AppTheme.darkGray.withValues(alpha: 0.7)),
              const SizedBox(height: 16),

              const Text(
                'Plugins & Packages',
                style: TextStyle(
                  color: AppTheme.yellow,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...plugins.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 175,
                        child: Text(
                          p.$1,
                          style: const TextStyle(
                            color: AppTheme.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.$2,
                          style: const TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.yellow,
                    side: BorderSide(
                      color: AppTheme.yellow.withValues(alpha: 0.6),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    showLicensePage(
                      context: context,
                      applicationName: 'Do Nothing',
                      applicationVersion: '1.0.2+2',
                    );
                  },
                  child: const Text('View Open-Source Licenses'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.yellow,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              value.toStringAsFixed(1),
              style: const TextStyle(
                color: AppTheme.yellow,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: AppTheme.yellow,
          inactiveColor: AppTheme.darkGray,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppTheme.lightGray,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppTheme.yellow,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildTimePicker(
    BuildContext context,
    TimeOfDay initialTime,
    ValueChanged<TimeOfDay> onSelected,
  ) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: initialTime,
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppTheme.yellow,
                onPrimary: AppTheme.darkPurple,
                surface: AppTheme.surface,
                onSurface: AppTheme.white,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) {
          onSelected(picked);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Reminder Time',
              style: TextStyle(color: AppTheme.white, fontSize: 15),
            ),
            Text(
              initialTime.format(context),
              style: const TextStyle(
                color: AppTheme.yellow,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
