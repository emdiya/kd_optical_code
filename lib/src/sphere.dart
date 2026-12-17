import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'config.dart';
import 'controller.dart';

/// Animated particle visualization. It does not encode or authenticate data.
class KDOpticalSphere extends StatefulWidget {
  const KDOpticalSphere({
    super.key,
    this.size = 320,
    this.config = KDOpticalCodeConfig.blue,
    this.controller,
    this.seed = 42,
  });
  final double size;
  final KDOpticalCodeConfig config;
  final KDOpticalCodeController? controller;
  final int seed;

  @override
  State<KDOpticalSphere> createState() => _SphereState();
}

class _SphereState extends State<KDOpticalSphere>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final _clock = ValueNotifier<double>(0);
  late List<_Particle> _particles;
  Duration? _last;
  int _revision = 0;
  bool _motionAllowed = true;
  bool _active = true;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    widget.config.validate();
    _active = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _particles = _generate(widget.config.particleCount, widget.seed);
    _ticker = createTicker(_tick);
    WidgetsBinding.instance.addObserver(this);
    _attach();
  }

  void _attach() {
    _revision = widget.controller?.resetRevision ?? 0;
    widget.controller?.addListener(_onControl);
  }

  void _onControl() {
    final revision = widget.controller?.resetRevision ?? 0;
    if (revision != _revision) {
      _revision = revision;
      _clock.value = 0;
    }
    _sync();
  }

  void _tick(Duration elapsed) {
    final previous = _last;
    _last = elapsed;
    if (previous == null) return;
    final dt = math.min((elapsed - previous).inMicroseconds / 1e6, 0.05);
    _clock.value +=
        dt * widget.config.animationSpeed * (widget.controller?.speed ?? 1);
  }

  void _sync() {
    final running = _active &&
        _motionAllowed &&
        _tickerEnabled &&
        widget.config.enableAnimation &&
        widget.config.animationSpeed > 0 &&
        (widget.controller?.isPlaying ?? true) &&
        (widget.controller?.speed ?? 1) > 0;
    if (running && !_ticker.isActive) {
      _last = null;
      _ticker.start();
    } else if (!running && _ticker.isActive) {
      _ticker.stop();
      _last = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionAllowed = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    _tickerEnabled = TickerMode.of(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant KDOpticalSphere oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.config.validate();
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onControl);
      _attach();
    }
    if (widget.seed != oldWidget.seed ||
        widget.config.particleCount != oldWidget.config.particleCount) {
      _particles = _generate(widget.config.particleCount, widget.seed);
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller?.removeListener(_onControl);
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.size.isFinite || widget.size <= 0) {
      throw ArgumentError.value(widget.size, 'size');
    }
    return Semantics(
      label: 'Decorative optical particle sphere, not scannable',
      image: true,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _SpherePainter(_particles, _clock, widget.config),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle(this.x, this.y, this.z, this.radius, this.opacity);
  final double x, y, z, radius, opacity;
}

List<_Particle> _generate(int count, int seed) {
  final random = math.Random(seed);
  final angle = math.pi * (3 - math.sqrt(5));
  return List<_Particle>.generate(count, (i) {
    final y = 1 - 2 * (i + 0.5) / count;
    final r = math.sqrt(1 - y * y);
    final a = i * angle;
    // Mix the spherical shell with interior points for organic depth.
    final shell = 0.50 + 0.50 * math.pow(random.nextDouble(), 0.35).toDouble();
    return _Particle(
        math.cos(a) * r * shell,
        y * shell,
        math.sin(a) * r * shell,
        0.35 + random.nextDouble() * 0.9,
        0.22 + random.nextDouble() * 0.66);
  }, growable: false);
}

class _SpherePainter extends CustomPainter {
  _SpherePainter(this.particles, this.clock, this.config)
      : super(repaint: clock);
  final List<_Particle> particles;
  final ValueNotifier<double> clock;
  final KDOpticalCodeConfig config;
  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, _paint..color = config.backgroundColor);
    final center = size.center(Offset.zero);
    final scale = size.shortestSide / 320;
    final radius = size.shortestSide * 0.34;
    final t = clock.value;
    final yaw = t * config.rotationSpeed * 2;
    final pitch = 0.16 * math.sin(t * 0.8);
    final cy = math.cos(yaw), sy = math.sin(yaw);
    final cp = math.cos(pitch), sp = math.sin(pitch);
    for (final p in particles) {
      final x = p.x * cy - p.z * sy;
      final z0 = p.x * sy + p.z * cy;
      final y = p.y * cp - z0 * sp;
      final z = p.y * sp + z0 * cp;
      final wave =
          1 + math.sin(p.y * 9 + t * 2 + p.x * 5) * config.waveIntensity;
      final perspective = 3 / (3 - z);
      final position = center + Offset(x, y) * (radius * wave * perspective);
      final depth = ((z + 1) / 2).clamp(0.0, 1.0).toDouble();
      final color =
          Color.lerp(config.secondaryColor, config.primaryColor, depth)!;
      final alpha = p.opacity * (0.22 + 0.78 * depth);
      final dot = p.radius * config.particleSize * scale * perspective;
      if (config.glowIntensity > 0) {
        _paint.color =
            color.withValues(alpha: alpha * config.glowIntensity * 0.18);
        canvas.drawCircle(position, dot * 2.4, _paint);
      }
      _paint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(position, dot, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SpherePainter oldDelegate) =>
      oldDelegate.config != config ||
      oldDelegate.particles != particles ||
      oldDelegate.clock != clock;
}
