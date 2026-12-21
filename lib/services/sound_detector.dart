import 'dart:async';
import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';
import 'package:do_nothing/services/permissions_service.dart';

class SoundDetector {
  final AudioRecorder _recorder = AudioRecorder();
  Timer? _recordingTimer;
  String? _currentTempPath;

  final StreamController<bool> _soundController =
      StreamController<bool>.broadcast();
  Stream<bool> get soundStream => _soundController.stream;

  bool _isTalking = false;
  bool get isTalking => _isTalking;

  /// Amplitude threshold in dB (range: -60.0 most sensitive to -20.0 least sensitive).
  double soundThreshold = -45.0;
  static const Duration checkInterval = Duration(milliseconds: 300);

  /// Accepts either a dB value directly (e.g. -60.0 to -20.0 from SettingsService)
  /// or a normalized sensitivity value (0.0 to 1.0).
  void setSensitivity(double sensitivity) {
    if (sensitivity <= 0.0) {
      // Direct dB threshold from settings (-60.0 to -20.0)
      soundThreshold = sensitivity.clamp(-60.0, -20.0);
    } else {
      // Normalized 0.0..1.0 scale -> -60.0.. -20.0 dB
      soundThreshold = -60.0 + (sensitivity.clamp(0.0, 1.0) * 40.0);
    }
  }

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  final PermissionsService _permissionsService = PermissionsService();

  Future<Result<bool>> requestPermission() async {
    return await _permissionsService.requestMicrophonePermission();
  }

  Future<Result<void>> start() async {
    try {
      await stop();
      await _cleanupStaleTempFiles();

      final permissionResult = await requestPermission();
      if (permissionResult.isFailure) {
        final error = permissionResult.fold((l) => l, (r) => '');
        AppLogger.w('Microphone permission denied: $error');
        return failure(error);
      }

      final hasPermission = permissionResult.fold((l) => false, (r) => r);
      if (!hasPermission) {
        AppLogger.w('Microphone permission not granted');
        return failure('Microphone permission is required for sound detection');
      }

      if (!await _recorder.hasPermission()) {
        AppLogger.w('Recorder permission denied');
        return failure('Recorder permission denied');
      }

      final directory = await getTemporaryDirectory();
      _currentTempPath =
          '${directory.path}/temp_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _currentTempPath!,
      );
      _isRecording = true;
      _startMonitoring();
      AppLogger.i(
        'Sound detector started (threshold: ${soundThreshold.toStringAsFixed(1)} dB)',
      );
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to start sound detector', e, stackTrace);
      await _deleteCurrentTempFile();
      return failure('Failed to start sound detection: $e');
    }
  }

  void _startMonitoring() {
    _recordingTimer = Timer.periodic(checkInterval, (timer) async {
      if (!_isRecording) {
        timer.cancel();
        return;
      }

      try {
        final amplitude = await _recorder.getAmplitude();
        final db = amplitude.current;

        final wasTalking = _isTalking;
        _isTalking = db > soundThreshold;

        if (wasTalking != _isTalking && !_soundController.isClosed) {
          _soundController.add(_isTalking);
          if (_isTalking) {
            AppLogger.d(
              'Sound detected: ${db.toStringAsFixed(2)} dB (threshold: ${soundThreshold.toStringAsFixed(1)} dB)',
            );
          }
        }
      } catch (e, stackTrace) {
        AppLogger.e('Error getting amplitude', e, stackTrace);
      }
    });
  }

  Future<void> stop() async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    if (_isRecording) {
      try {
        await _recorder.stop();
      } catch (e) {
        AppLogger.w('Error stopping recorder', e);
      }
      _isRecording = false;
    }
    _isTalking = false;
    await _deleteCurrentTempFile();
  }

  Future<void> _deleteCurrentTempFile() async {
    final path = _currentTempPath;
    _currentTempPath = null;
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      AppLogger.w('Failed to delete temp audio file: $path', e);
    }
  }

  Future<void> _cleanupStaleTempFiles() async {
    try {
      final directory = await getTemporaryDirectory();
      final entries = directory.listSync();
      for (final entry in entries) {
        if (entry is File && entry.path.contains('temp_audio_')) {
          try {
            await entry.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  void dispose() {
    stop();
    _recorder.dispose();
    if (!_soundController.isClosed) {
      _soundController.close();
    }
  }
}
