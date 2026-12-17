import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'config.dart';
import 'qr_matrix.dart';
import 'qr_render.dart';

/// Static QR export utilities. Optical animation export is not supported.
abstract final class KDOpticalCodeExporter {
  static QrRenderStyle _style(
      KDOpticalCodeMode mode, Color fg, Color bg, double dot) {
    if (mode == KDOpticalCodeMode.optical) {
      throw ArgumentError('Optical mode does not contain an exportable QR.');
    }
    return QrRenderStyle(fg, bg, mode == KDOpticalCodeMode.particle, dot);
  }

  /// Creates a PNG of exactly [size] pixels on each side.
  /// Modules use integer pixel sizes, with any extra margin kept outside them.
  static Future<Uint8List> toPng({
    required String data,
    int size = 1024,
    KDOpticalCodeMode mode = KDOpticalCodeMode.standard,
    Color foregroundColor = Colors.black,
    Color backgroundColor = Colors.white,
    KDQrErrorCorrection errorCorrection = KDQrErrorCorrection.high,
    double dotScale = 0.95,
  }) async {
    final style = _style(mode, foregroundColor, backgroundColor, dotScale);
    final matrix = KDQrMatrix.encode(data, errorCorrection: errorCorrection);
    final modules = matrix.size + 8;
    if (size < modules * 4 || size > 4096) {
      throw ArgumentError.value(
          size, 'size', 'Expected ${modules * 4}–4096 pixels.');
    }
    final side = (size ~/ modules) * modules;
    final offset = ((size - side) ~/ 2).toDouble();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        Paint()..color = backgroundColor);
    canvas.translate(offset, offset);
    paintQr(canvas, Size.square(side.toDouble()), matrix, style);
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(size, size);
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) throw StateError('PNG encoding failed.');
        return bytes.buffer
            .asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  /// Creates a self-contained SVG with a module-coordinate viewBox.
  static String toSvg({
    required String data,
    int size = 1024,
    KDOpticalCodeMode mode = KDOpticalCodeMode.standard,
    Color foregroundColor = Colors.black,
    Color backgroundColor = Colors.white,
    KDQrErrorCorrection errorCorrection = KDQrErrorCorrection.high,
    double dotScale = 0.95,
  }) {
    if (size <= 0 || size > 4096) throw ArgumentError.value(size, 'size');
    final style = _style(mode, foregroundColor, backgroundColor, dotScale);
    final matrix = KDQrMatrix.encode(data, errorCorrection: errorCorrection);
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
    final n = matrix.size + 8;
    final out = StringBuffer(
        '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 $n $n">')
      ..write('<rect width="$n" height="$n" fill="${hex(backgroundColor)}"/>')
      ..write('<g fill="${hex(foregroundColor)}">');
    for (var r = 0; r < matrix.size; r++) {
      for (var c = 0; c < matrix.size; c++) {
        if (!matrix.isDark(r, c)) continue;
        if (style.circle(matrix, r, c)) {
          out.write(
              '<circle cx="${c + 4.5}" cy="${r + 4.5}" r="${dotScale / 2}"/>');
        } else {
          out.write('<rect x="${c + 4}" y="${r + 4}" width="1" height="1"/>');
        }
      }
    }
    out.write('</g></svg>');
    return out.toString();
  }
}
