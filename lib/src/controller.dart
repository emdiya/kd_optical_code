import 'package:flutter/foundation.dart';

/// Optional external sphere controls. The caller owns and disposes this object.
/// Multiple spheres may listen to the same controller.
class KDOpticalCodeController extends ChangeNotifier {
  bool _playing = true;
  double _speed = 1;
  int _revision = 0;
  bool _disposed = false;

  /// Whether playback is requested (system accessibility may override it).
  bool get isPlaying => _playing;

  /// Playback multiplier.
  double get speed => _speed;

  /// Increments on reset.
  int get resetRevision => _revision;

  void _check() {
    if (_disposed) throw StateError('Controller has been disposed.');
  }

  /// Resumes animation.
  void play() {
    _check();
    if (_playing) return;
    _playing = true;
    notifyListeners();
  }

  /// Freezes the current animation frame.
  void pause() {
    _check();
    if (!_playing) return;
    _playing = false;
    notifyListeners();
  }

  /// Resets the animation phase without changing playback state.
  void reset() {
    _check();
    _revision++;
    notifyListeners();
  }

  /// Reacts to a detection event from an external scanner.
  void signalScanDetected({double speed = 2.5}) {
    _check();
    setSpeed(speed);
    reset();
    play();
  }

  /// Changes playback multiplier, between zero and four.
  void setSpeed(double value) {
    _check();
    if (!value.isFinite || value < 0 || value > 4) {
      throw ArgumentError.value(value, 'speed', 'Expected 0–4.');
    }
    if (_speed == value) return;
    _speed = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _check();
    _disposed = true;
    super.dispose();
  }
}
