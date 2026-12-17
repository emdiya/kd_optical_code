import 'package:flutter/material.dart';
import 'config.dart';
import 'controller.dart';
import 'qr_matrix.dart';
import 'qr_render.dart';
import 'sphere.dart';

/// Standard, static QR code.
class KDQrCode extends StatelessWidget {
  const KDQrCode({
    super.key,
    required this.data,
    this.size = 240,
    this.foregroundColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.errorCorrection = KDQrErrorCorrection.high,
  });
  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final KDQrErrorCorrection errorCorrection;

  @override
  Widget build(BuildContext context) => _QrView(
        data: data,
        size: size,
        foreground: foregroundColor,
        background: backgroundColor,
        errorCorrection: errorCorrection,
        particle: false,
        dotScale: 1,
      );
}

/// Static QR code using round data modules and unchanged structural modules.
class KDParticleQr extends StatelessWidget {
  const KDParticleQr({
    super.key,
    required this.data,
    this.size = 280,
    this.foregroundColor = const Color(0xFF1265B9),
    this.backgroundColor = Colors.white,
    this.errorCorrection = KDQrErrorCorrection.high,
    this.dotScale = 0.95,
  });
  final String data;
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final KDQrErrorCorrection errorCorrection;
  final double dotScale;

  @override
  Widget build(BuildContext context) => _QrView(
        data: data,
        size: size,
        foreground: foregroundColor,
        background: backgroundColor,
        errorCorrection: errorCorrection,
        particle: true,
        dotScale: dotScale,
      );
}

/// Selects a QR rendering mode or a data-free animated sphere.
class KDOpticalCode extends StatelessWidget {
  const KDOpticalCode({
    super.key,
    this.data,
    this.mode = KDOpticalCodeMode.standard,
    this.size = 320,
    this.config = KDOpticalCodeConfig.blue,
    this.errorCorrection = KDQrErrorCorrection.high,
    this.controller,
  });
  final String? data;
  final KDOpticalCodeMode mode;
  final double size;
  final KDOpticalCodeConfig config;
  final KDQrErrorCorrection errorCorrection;
  final KDOpticalCodeController? controller;

  @override
  Widget build(BuildContext context) {
    if (mode == KDOpticalCodeMode.optical) {
      if (data != null) {
        throw ArgumentError(
            'Optical animation has no encoded data; omit data.');
      }
      return KDOpticalSphere(
          size: size, config: config, controller: controller);
    }
    if (data == null) throw ArgumentError('QR modes require data.');
    return _QrView(
      data: data!,
      size: size,
      foreground: config.primaryColor,
      background: config.backgroundColor,
      errorCorrection: errorCorrection,
      particle: mode == KDOpticalCodeMode.particle,
      dotScale: 0.95,
    );
  }
}

class _QrView extends StatefulWidget {
  const _QrView({
    required this.data,
    required this.size,
    required this.foreground,
    required this.background,
    required this.errorCorrection,
    required this.particle,
    required this.dotScale,
  });
  final String data;
  final double size;
  final Color foreground;
  final Color background;
  final KDQrErrorCorrection errorCorrection;
  final bool particle;
  final double dotScale;
  @override
  State<_QrView> createState() => _QrViewState();
}

class _QrViewState extends State<_QrView> {
  late KDQrMatrix _matrix;
  void _encode() {
    _matrix =
        KDQrMatrix.encode(widget.data, errorCorrection: widget.errorCorrection);
  }

  @override
  void initState() {
    super.initState();
    _encode();
  }

  @override
  void didUpdateWidget(covariant _QrView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.errorCorrection != widget.errorCorrection) {
      _encode();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.size.isFinite || widget.size <= 0) {
      throw ArgumentError.value(widget.size, 'size');
    }
    final style = QrRenderStyle(
        widget.foreground, widget.background, widget.particle, widget.dotScale);
    return Semantics(
      label: widget.particle ? 'Particle QR code' : 'QR code',
      image: true,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(painter: _QrPainter(_matrix, style)),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.matrix, this.style);
  final KDQrMatrix matrix;
  final QrRenderStyle style;
  @override
  void paint(Canvas canvas, Size size) => paintQr(canvas, size, matrix, style);
  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.matrix != matrix ||
      oldDelegate.style.foreground != style.foreground ||
      oldDelegate.style.background != style.background ||
      oldDelegate.style.particle != style.particle ||
      oldDelegate.style.dotScale != style.dotScale;
}
