import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:do_nothing/models/game_mode.dart';
import 'package:do_nothing/screens/game_over_screen.dart';
import 'package:do_nothing/services/background_sound_service.dart';
import 'package:do_nothing/services/motion_detector.dart';
import 'package:do_nothing/services/permissions_service.dart';
import 'package:do_nothing/services/settings_service.dart';
import 'package:do_nothing/services/sound_detector.dart';
import 'package:do_nothing/services/zen_coins_service.dart';
import 'package:do_nothing/theme/app_theme.dart';
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/permission_helper.dart';

/// Prompts the user to choose Hands Off vs Finger Hold before a Stillness session.
Future<StillnessStyle?> showStillnessStylePicker(BuildContext context) {
  return showModalBottomSheet<StillnessStyle>(
    context: context,
    backgroundColor: AppTheme.darkPurple,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              'Choose Stillness Style',
              style: TextStyle(
                color: AppTheme.yellow,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _StillnessStyleTile(
              icon: Icons.phone_android,
              title: StillnessStyle.handsOff.displayName,
              subtitle: StillnessStyle.handsOff.description,
              onTap: () => Navigator.pop(context, StillnessStyle.handsOff),
            ),
            const SizedBox(height: 12),
            _StillnessStyleTile(
              icon: Icons.fingerprint,
              title: StillnessStyle.fingerHold.displayName,
              subtitle: StillnessStyle.fingerHold.description,
              onTap: () => Navigator.pop(context, StillnessStyle.fingerHold),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StillnessStyleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _StillnessStyleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.yellow.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.yellow, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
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
            const Icon(Icons.chevron_right, color: AppTheme.lightGray),
          ],
        ),
      ),
    );
  }
}

enum _SessionPhase { ready, settling, active, ending }

class SessionScreen extends StatefulWidget {
  final GameMode mode;
  final StillnessStyle stillnessStyle;

  const SessionScreen({
    super.key,
    required this.mode,
    this.stillnessStyle = StillnessStyle.handsOff,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const int _settleSeconds = 3;
  static const double _maxFingerDriftPx = 18.0;
  static const List<int?> _goalOptionsMinutes = [null, 1, 5, 10];

  final MotionDetector _motionDetector = MotionDetector();
  final SoundDetector _soundDetector = SoundDetector();
  final BackgroundSoundService _soundService = BackgroundSoundService();
  final PermissionsService _permissionsService = PermissionsService();

  late StillnessStyle _stillnessStyle;
  _SessionPhase _phase = _SessionPhase.ready;
  int _settleCountdown = _settleSeconds;
  int? _selectedGoalMinutes;

  bool _isMoving = false;
  bool _isTalking = false;
  bool _isTouching = false;
  Offset? _holdStartPosition;

  double _sessionStartCoins = 0.0;
  Duration _sessionDuration = Duration.zero;
  int _ticksSincePersist = 0;

  Timer? _settleTimer;
  Timer? _sessionTimer;
  StreamSubscription<bool>? _motionSubscription;
  StreamSubscription<bool>? _soundSubscription;

  late final AnimationController _breathController;
  late final Animation<double> _breathAnimation;
  late final AnimationController _pulseController;
  bool _isInhaling = true;

  bool get _isMeditation => widget.mode == GameMode.meditation;
  bool get _isBreath => widget.mode == GameMode.breath;
  bool get _isStillness => widget.mode == GameMode.stillness;
  bool get _isFingerHold =>
      _isStillness && _stillnessStyle == StillnessStyle.fingerHold;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stillnessStyle = widget.stillnessStyle;

    _breathController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _breathAnimation = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
    _breathController.addStatusListener(_onBreathStatus);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    if (!_isMeditation) {
      _setupSensorListeners();
    }
  }

  void _onBreathStatus(AnimationStatus status) {
    if (_phase != _SessionPhase.active || !_isBreath) return;

    final coinsService = context.read<ZenCoinsService>();
    if (status == AnimationStatus.completed) {
      setState(() => _isInhaling = false);
      _breathController.reverse();
      coinsService.addCoins(0.5, persist: false);
    } else if (status == AnimationStatus.dismissed) {
      setState(() => _isInhaling = true);
      _breathController.forward();
      coinsService.addCoins(1.0, persist: false);
    }
  }

  void _setupSensorListeners() {
    _motionSubscription = _motionDetector.motionStream.listen((isMoving) {
      if (!mounted) return;
      setState(() => _isMoving = isMoving);
      if (isMoving && _phase == _SessionPhase.active) {
        _endSession(
          reason: 'Movement detected.\nYou moved your device.',
          isCompleted: false,
        );
      }
    });

    if (_isStillness) {
      _soundSubscription = _soundDetector.soundStream.listen((isTalking) {
        if (!mounted) return;
        setState(() => _isTalking = isTalking);
        if (isTalking && _phase == _SessionPhase.active) {
          _endSession(
            reason: 'Sound detected.\nYou spoke or made noise.',
            isCompleted: false,
          );
        }
      });
    }
  }

  Future<void> _beginSettle() async {
    if (_phase != _SessionPhase.ready) return;

    if (_isMeditation) {
      setState(() {
        _phase = _SessionPhase.settling;
        _sessionDuration = Duration.zero;
      });
      await _startActiveSession();
      return;
    }

    final settings = context.read<SettingsService>();
    _motionDetector.setSensitivity(settings.motionSensitivity);
    _soundDetector.setSensitivity(settings.soundSensitivity);

    setState(() {
      _phase = _SessionPhase.settling;
      _settleCountdown = _settleSeconds;
      _isMoving = false;
      _isTalking = false;
      _isTouching = false;
      _sessionDuration = Duration.zero;
      _isInhaling = true;
    });

    if (_isStillness && settings.soundDetectionEnabled) {
      final granted = await _permissionsService.isMicrophoneGranted();
      if (!granted && mounted) {
        final proceed = await PermissionHelper.showRationaleDialog(
          context,
          title: 'Microphone Access Required',
          message: 'Do Nothing uses the microphone solely during Stillness mode to detect ambient noise. Audio is never recorded or transmitted.',
        );
        if (!proceed) return;

        final permResult = await _permissionsService.requestMicrophonePermission();
        if (permResult.isLeft() && mounted) {
          await PermissionHelper.showOpenSettingsDialog(
            context,
            title: 'Permission Required',
            message: 'Microphone access is needed for sound detection. Please enable it in Settings.',
          );
        }
      }
    }

    if (!mounted || _phase != _SessionPhase.settling) return;

    _settleTimer?.cancel();
    _settleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _phase != _SessionPhase.settling) {
        timer.cancel();
        return;
      }
      if (_settleCountdown <= 1) {
        timer.cancel();
        _startActiveSession();
      } else {
        setState(() => _settleCountdown--);
      }
    });
  }

  Future<void> _startFingerHold(PointerDownEvent event) async {
    if (_phase != _SessionPhase.ready) return;

    final settings = context.read<SettingsService>();
    _motionDetector.setSensitivity(settings.motionSensitivity);
    _soundDetector.setSensitivity(settings.soundSensitivity);
    _holdStartPosition = event.position;

    setState(() {
      _phase = _SessionPhase.settling;
      _isMoving = false;
      _isTalking = false;
      _isTouching = false;
      _sessionDuration = Duration.zero;
    });

    await _startActiveSession();
  }

  void _onFingerHoldMove(PointerMoveEvent event) {
    if (!_isFingerHold || _phase != _SessionPhase.active) return;
    final start = _holdStartPosition;
    if (start == null) return;
    if ((event.position - start).distance > _maxFingerDriftPx) {
      _endSession(
        reason: 'Finger moved.\nKeep your finger steady on the circle.',
        isCompleted: false,
      );
    }
  }

  void _onFingerHoldRelease() {
    if (!_isFingerHold || _phase != _SessionPhase.active) return;
    _endSession(
      reason: 'Finger lifted.\nKeep resting your finger on the circle.',
      isCompleted: false,
    );
  }

  Future<void> _startActiveSession() async {
    if (!mounted || _phase != _SessionPhase.settling) return;

    final settings = context.read<SettingsService>();
    final coinsService = context.read<ZenCoinsService>();
    _sessionStartCoins = coinsService.coins;
    _ticksSincePersist = 0;

    setState(() {
      _phase = _SessionPhase.active;
      _sessionDuration = Duration.zero;
    });

    if (settings.hapticEnabled) {
      HapticFeedback.lightImpact();
    }

    if (_isMeditation) {
      final res = await _soundService.start(settings.selectedAmbientSound);
      res.fold(
        (err) => AppLogger.w('Ambient sound failed: $err'),
        (_) {},
      );
      _pulseController.repeat(reverse: true);
    } else {
      _motionDetector.start(autoCalibrate: true);
      if (_isStillness && settings.soundDetectionEnabled) {
        final soundResult = await _soundDetector.start();
        if (soundResult.isLeft()) {
          AppLogger.w('Sound detector unavailable');
        }
      }
      if (_isBreath) {
        _breathController.forward(from: 0.0);
      } else {
        _pulseController.repeat(reverse: true);
      }
    }

    if (!mounted || _phase != _SessionPhase.active) return;

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted || _phase != _SessionPhase.active) {
        timer.cancel();
        return;
      }

      final nextDuration = Duration(seconds: _sessionDuration.inSeconds + 1);
      setState(() => _sessionDuration = nextDuration);

      if (!_isBreath) {
        await coinsService.addCoins(0.1, persist: false);
      }

      _ticksSincePersist++;
      if (_ticksSincePersist >= 5) {
        _ticksSincePersist = 0;
        await coinsService.persistIfDirty();
      }

      if (_selectedGoalMinutes != null &&
          nextDuration.inSeconds >= _selectedGoalMinutes! * 60) {
        timer.cancel();
        _endSession(
          reason: 'You completed your $_selectedGoalMinutes minute session.',
          isCompleted: true,
        );
      }
    });
  }

  Future<void> _endSession({
    required String reason,
    required bool isCompleted,
  }) async {
    if (_phase == _SessionPhase.ending || _phase == _SessionPhase.ready) {
      return;
    }

    _phase = _SessionPhase.ending;
    _holdStartPosition = null;
    _settleTimer?.cancel();
    _sessionTimer?.cancel();
    _breathController.stop();
    _pulseController.stop();
    _motionDetector.stop();
    await _soundDetector.stop();
    await _soundService.stop();

    if (!mounted) return;
    final settings = context.read<SettingsService>();
    final coinsService = context.read<ZenCoinsService>();

    if (settings.hapticEnabled) {
      if (isCompleted) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
      }
    }

    final coinsEarned = (coinsService.coins - _sessionStartCoins).clamp(
      0.0,
      double.infinity,
    );
    final isNewBest = await coinsService.recordSession(_sessionDuration);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameOverScreen(
          reason: reason,
          sessionDuration: _sessionDuration,
          coinsEarned: coinsEarned,
          isCompleted: isCompleted,
          isNewBest: isNewBest,
          onRetry: () async {
            Navigator.pop(context);
            if (!mounted) return;
            setState(() {
              _phase = _SessionPhase.ready;
              _isMoving = false;
              _isTalking = false;
              _isTouching = false;
              _sessionDuration = Duration.zero;
            });

            if (_isStillness) {
              final picked = await showStillnessStylePicker(context);
              if (picked == null || !mounted) return;
              setState(() => _stillnessStyle = picked);
              if (picked == StillnessStyle.handsOff) {
                _beginSettle();
              }
            } else {
              _beginSettle();
            }
          },
          onHome: () {
            Navigator.pop(context);
            if (mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    ).then((_) {
      if (mounted && _phase == _SessionPhase.ending) {
        setState(() {
          _phase = _SessionPhase.ready;
          _isMoving = false;
          _isTalking = false;
          _isTouching = false;
        });
      }
    });
  }

  void _handleScreenTap() {
    if (_isFingerHold) return;
    if (_phase == _SessionPhase.ready) {
      _beginSettle();
    } else if (_phase == _SessionPhase.active && !_isMeditation) {
      setState(() => _isTouching = true);
      _endSession(
        reason: 'Touch detected.\nYou touched the screen.',
        isCompleted: false,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_phase == _SessionPhase.active || _phase == _SessionPhase.settling) {
        _endSession(
          reason: 'Session interrupted.\nApp was sent to the background.',
          isCompleted: false,
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settleTimer?.cancel();
    _sessionTimer?.cancel();
    _motionSubscription?.cancel();
    _soundSubscription?.cancel();
    _breathController.dispose();
    _pulseController.dispose();
    _motionDetector.dispose();
    _soundDetector.dispose();
    _soundService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coins = context.watch<ZenCoinsService>().coins;
    final settings = context.watch<SettingsService>();
    final isActive = _phase == _SessionPhase.active;
    final isSettling = _phase == _SessionPhase.settling;
    final isDisturbed = _isMoving || _isTalking || _isTouching;

    final currentSound = BackgroundSoundService.availableSounds.firstWhere(
      (s) => s.id == settings.selectedAmbientSound,
      orElse: () => BackgroundSoundService.availableSounds.first,
    );

    return Scaffold(
      backgroundColor: AppTheme.darkPurple,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _handleScreenTap(),
          child: Stack(
            children: [
              // Main content
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 72,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCenterCircle(
                        isActive: isActive,
                        isSettling: isSettling,
                        isDisturbed: isDisturbed,
                        currentSound: currentSound,
                      ),
                      const SizedBox(height: 36),

                      if (_phase == _SessionPhase.ready) ...[
                        Text(
                          _isFingerHold
                              ? 'Rest one finger on the circle'
                              : widget.mode.subtitle,
                          style: const TextStyle(
                            color: AppTheme.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isFingerHold
                              ? 'Press & hold to start • Lifting ends the session'
                              : 'Tap anywhere to start',
                          style: const TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        _buildGoalSelector(),
                      ],

                      if (isSettling && !_isMeditation && !_isFingerHold) ...[
                        const Text(
                          'Set your phone down & relax…',
                          style: TextStyle(
                            color: AppTheme.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Detection arms when countdown ends',
                          style: TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 13,
                          ),
                        ),
                      ],

                      if (isActive) ...[
                        Text(
                          _formatDuration(_sessionDuration),
                          style: const TextStyle(
                            color: AppTheme.white,
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (_selectedGoalMinutes != null) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: 180,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value:
                                    (_sessionDuration.inSeconds /
                                            (_selectedGoalMinutes! * 60))
                                        .clamp(0.0, 1.0),
                                backgroundColor: AppTheme.lightPurple,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.yellow,
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Goal: $_selectedGoalMinutes min',
                            style: const TextStyle(
                              color: AppTheme.lightGray,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),

                        if (_isStillness)
                          _buildRuleBadges(settings.soundDetectionEnabled),
                        if (_isBreath)
                          Column(
                            children: [
                              Text(
                                _isInhaling
                                    ? 'Breathe in slowly…'
                                    : 'Breathe out slowly…',
                                style: const TextStyle(
                                  color: AppTheme.yellow,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Inhale +0.5  •  Exhale +1.0 Zen Points',
                                style: TextStyle(
                                  color: AppTheme.lightGray,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        if (_isMeditation) ...[
                          SizedBox(
                            width: 240,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.volume_down,
                                  color: AppTheme.lightGray,
                                  size: 18,
                                ),
                                Expanded(
                                  child: Slider(
                                    value: settings.backgroundSoundVolume,
                                    activeColor: AppTheme.yellow,
                                    inactiveColor: AppTheme.surface,
                                    onChanged: (value) async {
                                      await settings.setBackgroundSoundVolume(
                                        value,
                                      );
                                      await _soundService.setVolume(value);
                                    },
                                  ),
                                ),
                                const Icon(
                                  Icons.volume_up,
                                  color: AppTheme.lightGray,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => _endSession(
                              reason: 'Hope you feel refreshed.',
                              isCompleted: true,
                            ),
                            child: const Text(
                              'Finish Session',
                              style: TextStyle(
                                color: AppTheme.yellow,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),

              // Top Bar
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppTheme.white),
                      onPressed: () async {
                        _settleTimer?.cancel();
                        _sessionTimer?.cancel();
                        _motionDetector.stop();
                        _soundDetector.stop();
                        _soundService.stop();
                        await context.read<ZenCoinsService>().persistIfDirty();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.lightPurple,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.yellow.withValues(alpha: 0.7),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            coins.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppTheme.yellow,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.spa,
                            color: AppTheme.yellow,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleBadges(bool micEnabled) {
    Widget badge(IconData icon, String label, bool active) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: active ? AppTheme.yellow : AppTheme.darkGray,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: active ? AppTheme.lightGray : AppTheme.darkGray,
              fontSize: 12,
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 16,
      children: [
        badge(
          _isFingerHold ? Icons.fingerprint : Icons.touch_app,
          _isFingerHold ? 'Hold' : 'Touch',
          true,
        ),
        badge(Icons.vibration, 'Motion', true),
        badge(micEnabled ? Icons.mic : Icons.mic_off, 'Sound', micEnabled),
      ],
    );
  }

  Widget _buildCenterCircle({
    required bool isActive,
    required bool isSettling,
    required bool isDisturbed,
    required AmbientSound currentSound,
  }) {
    final bgColor = isActive && !isDisturbed
        ? (_isMeditation ? AppTheme.lightPurple : AppTheme.yellow)
        : isSettling
        ? AppTheme.surface
        : AppTheme.lightPurple;
    final labelColor = isActive && !isDisturbed && !_isMeditation
        ? AppTheme.darkPurple
        : AppTheme.white;

    final statusEmoji = _isMeditation
        ? currentSound.emoji
        : _isFingerHold
        ? '👆'
        : '🧘';
    final statusText = isSettling && !_isMeditation && !_isFingerHold
        ? '$_settleCountdown'
        : isActive
        ? (_isBreath
              ? (_isInhaling ? 'INHALE' : 'EXHALE')
              : _isMeditation
              ? currentSound.name.toUpperCase()
              : _isFingerHold
              ? 'HOLD'
              : 'STILL')
        : (_isFingerHold ? 'HOLD' : 'READY');

    final circleSize = _isBreath ? 280.0 : _isFingerHold ? 230.0 : 210.0;

    final circle = Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: isActive && !isDisturbed
              ? AppTheme.yellow
              : AppTheme.yellow.withValues(alpha: isSettling ? 0.8 : 0.35),
          width: _isBreath ? 4 : 3,
        ),
        boxShadow: isActive && !isDisturbed
            ? [
                BoxShadow(
                  color: AppTheme.yellow.withValues(
                    alpha: _isBreath ? 0.32 : 0.22,
                  ),
                  blurRadius: _isBreath ? 52 : 36,
                  spreadRadius: _isBreath ? 14 : 8,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isSettling || _isMeditation || _isFingerHold)
                Text(
                  statusEmoji,
                  style: TextStyle(fontSize: _isBreath && isActive ? 48 : 54),
                ),
              const SizedBox(height: 6),
              Text(
                statusText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: labelColor,
                  fontSize: isSettling && !_isMeditation && !_isFingerHold
                      ? 56
                      : _isMeditation && isActive
                      ? 16
                      : _isBreath && isActive
                      ? 30
                      : 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: isSettling && !_isMeditation && !_isFingerHold
                      ? 0
                      : 2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (_isBreath && isActive) ...[
                const SizedBox(height: 4),
                AnimatedBuilder(
                  animation: _breathController,
                  builder: (context, _) {
                    final progress = _isInhaling
                        ? _breathController.value
                        : 1.0 - _breathController.value;
                    final secsLeft = ((1.0 - progress) * 4).ceil().clamp(1, 4);
                    return Text(
                      '$secsLeft',
                      style: TextStyle(
                        color: labelColor.withValues(alpha: 0.75),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (_isBreath && isActive) {
      return RepaintBoundary(
        child: SizedBox(
          width: 310,
          height: 310,
          child: AnimatedBuilder(
            animation: _breathAnimation,
            builder: (context, child) {
              final haloScale = 0.72 + (_breathController.value * 0.36);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: haloScale,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.yellow.withValues(
                          alpha: 0.08 + (_breathController.value * 0.08),
                        ),
                        border: Border.all(
                          color: AppTheme.yellow.withValues(
                            alpha: 0.18 + (_breathController.value * 0.25),
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  Transform.scale(scale: _breathAnimation.value, child: child),
                ],
              );
            },
            child: circle,
          ),
        ),
      );
    }

    final wrapped = isActive
        ? RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) => Transform.scale(
                scale: 0.97 + (_pulseController.value * 0.05),
                child: child,
              ),
              child: circle,
            ),
          )
        : circle;

    if (_isFingerHold) {
      return Listener(
        onPointerDown: _startFingerHold,
        onPointerMove: _onFingerHoldMove,
        onPointerUp: (_) => _onFingerHoldRelease(),
        onPointerCancel: (_) => _onFingerHoldRelease(),
        child: wrapped,
      );
    }

    return wrapped;
  }

  Widget _buildGoalSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: _goalOptionsMinutes.map((minutes) {
        final selected = _selectedGoalMinutes == minutes;
        final label = minutes == null ? 'Open' : '${minutes}m';
        return ChoiceChip(
          label: Text(label),
          selected: selected,
          selectedColor: AppTheme.yellow,
          backgroundColor: AppTheme.surface,
          labelStyle: TextStyle(
            color: selected ? AppTheme.darkPurple : AppTheme.white,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide(
            color: selected
                ? AppTheme.yellow
                : AppTheme.lightGray.withValues(alpha: 0.3),
          ),
          onSelected: (_) => setState(() => _selectedGoalMinutes = minutes),
        );
      }).toList(),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return '${twoDigits(duration.inHours)}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
