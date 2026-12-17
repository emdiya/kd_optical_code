import 'package:flutter/material.dart';
import 'qr_matrix.dart';

/// Internal shared geometry for widgets and exports.
class QrRenderStyle {
  QrRenderStyle(
      this.foreground, this.background, this.particle, this.dotScale) {
    if (!dotScale.isFinite || dotScale < 0.85 || dotScale > 1) {
      throw ArgumentError.value(dotScale, 'dotScale', 'Expected 0.85–1.');
    }
    final f = foreground.computeLuminance();
    final b = background.computeLuminance();
    if (foreground.a != 1 ||
        background.a != 1 ||
        b <= f ||
        (b + 0.05) / (f + 0.05) < 4.5) {
      throw ArgumentError(
          'QR needs opaque dark-on-light colors with contrast >= 4.5:1.');
    }
  }
  final Color foreground;
  final Color background;
  final bool particle;
  final double dotScale;

  bool circle(KDQrMatrix matrix, int row, int col) =>
      particle && !matrix.isFunctional(row, col);
}

void paintQr(Canvas canvas, Size size, KDQrMatrix matrix, QrRenderStyle style) {
  final side = size.shortestSide;
  final step = side / (matrix.size + 8);
  final left = (size.width - side) / 2;
  final top = (size.height - side) / 2;
  final paint = Paint()..color = style.background;
  canvas.drawRect(Offset.zero & size, paint);
  paint.color = style.foreground;
  for (var row = 0; row < matrix.size; row++) {
    for (var col = 0; col < matrix.size; col++) {
      if (!matrix.isDark(row, col)) continue;
      final x = left + (col + 4) * step;
      final y = top + (row + 4) * step;
      if (style.circle(matrix, row, col)) {
        paint.isAntiAlias = true;
        canvas.drawCircle(Offset(x + step / 2, y + step / 2),
            step * style.dotScale / 2, paint);
      } else {
        paint.isAntiAlias = false;
        canvas.drawRect(Rect.fromLTWH(x, y, step, step), paint);
      }
    }
  }
}
