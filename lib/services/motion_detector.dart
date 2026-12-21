import 'dart:async';
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';
import 'package:do_nothing/utils/logger.dart';
import 'package:do_nothing/utils/result.dart';

class MotionDetector {
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  final StreamController<bool> _motionController =
      StreamController<bool>.broadcast();
  Stream<bool> get motionStream => _motionController.stream;

  bool _isMoving = false;
  bool get isMoving => _isMoving;

  bool _isCalibrated = false;
  bool get isCalibrated => _isCalibrated;

  // Thresholds for detecting movement
  double accelerometerThreshold = 0.35; // m/s² deviation from resting baseline
  double gyroscopeThreshold = 0.25; // rad/s rotation magnitude

  void setSensitivity(double sensitivity) {
    // sensitivity: 0.1 = most sensitive, 1.0 = least sensitive
    final clamped = sensitivity.clamp(0.1, 1.0);
    accelerometerThreshold = 0.15 + (clamped * 0.85); // Range: ~0.23 to 1.0
    gyroscopeThreshold = 0.1 + (clamped * 0.4); // Range: ~0.14 to 0.5
  }

  // Resting 3D accelerometer baseline (calibrated when session starts)
  double _baseAccelX = 0.0;
  double _baseAccelY = 0.0;
  double _baseAccelZ = 9.8;

  final List<double> _samplesX = [];
  final List<double> _samplesY = [];
  final List<double> _samplesZ = [];
  static const int _calibrationSampleCount = 10;

  bool _gyroMoving = false;
  bool _accelMoving = false;

  Result<void> start({bool autoCalibrate = true}) {
    try {
      stop();
      _isCalibrated = !autoCalibrate;

      _accelerometerSubscription = accelerometerEventStream().listen(
        (AccelerometerEvent event) {
          processAccelerometerSample(event.x, event.y, event.z);
        },
        onError: (error) {
          AppLogger.w('Accelerometer error (ignored)', error);
        },
      );

      _gyroscopeSubscription = gyroscopeEventStream().listen(
        (GyroscopeEvent event) {
          processGyroscopeSample(event.x, event.y, event.z);
        },
        onError: (error) {
          AppLogger.w('Gyroscope error (ignored)', error);
        },
      );

      AppLogger.i('Motion detector started');
      return success(null);
    } catch (e, stackTrace) {
      AppLogger.e('Failed to start motion detector', e, stackTrace);
      return failure('Failed to start motion detection: $e');
    }
  }

  /// Captures the device's current resting orientation as the baseline.
  void calibrateBaseline() {
    if (_samplesX.isEmpty) return;
    _baseAccelX = _samplesX.reduce((a, b) => a + b) / _samplesX.length;
    _baseAccelY = _samplesY.reduce((a, b) => a + b) / _samplesY.length;
    _baseAccelZ = _samplesZ.reduce((a, b) => a + b) / _samplesZ.length;
    _isCalibrated = true;
    AppLogger.d(
      'Motion baseline calibrated: '
      '(${_baseAccelX.toStringAsFixed(2)}, '
      '${_baseAccelY.toStringAsFixed(2)}, '
      '${_baseAccelZ.toStringAsFixed(2)})',
    );
  }

  /// Processes a single 3D accelerometer sample (exposed for unit testing).
  void processAccelerometerSample(double x, double y, double z) {
    if (!_isCalibrated) {
      _samplesX.add(x);
      _samplesY.add(y);
      _samplesZ.add(z);
      if (_samplesX.length >= _calibrationSampleCount) {
        calibrateBaseline();
      }
      return;
    }

    final dx = x - _baseAccelX;
    final dy = y - _baseAccelY;
    final dz = z - _baseAccelZ;
    final magnitude = math.sqrt(dx * dx + dy * dy + dz * dz);

    _accelMoving = magnitude > accelerometerThreshold;
    _updateMotionState();
  }

  /// Processes a single 3D gyroscope sample (exposed for unit testing).
  void processGyroscopeSample(double x, double y, double z) {
    if (!_isCalibrated) return;

    final rotationMagnitude = math.sqrt(x * x + y * y + z * z);
    _gyroMoving = rotationMagnitude > gyroscopeThreshold;
    _updateMotionState();
  }

  void _updateMotionState() {
    final moving = _accelMoving || _gyroMoving;
    if (moving != _isMoving) {
      _isMoving = moving;
      if (!_motionController.isClosed) {
        _motionController.add(_isMoving);
      }
    }
  }

  void stop() {
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
    _samplesX.clear();
    _samplesY.clear();
    _samplesZ.clear();
    _accelMoving = false;
    _gyroMoving = false;
    _isMoving = false;
    _isCalibrated = false;
  }

  void dispose() {
    stop();
    if (!_motionController.isClosed) {
      _motionController.close();
    }
  }
}
