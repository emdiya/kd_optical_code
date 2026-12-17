import 'package:qr/qr.dart';

/// QR error correction level.
enum KDQrErrorCorrection {
  low(QrErrorCorrectLevel.L),
  medium(QrErrorCorrectLevel.M),
  quartile(QrErrorCorrectLevel.Q),
  high(QrErrorCorrectLevel.H);

  const KDQrErrorCorrection(this.value);
  final int value;
}

/// Immutable encoded QR matrix with a conservative functional-module mask.
class KDQrMatrix {
  KDQrMatrix._(this.size, this._dark, this._functional);

  /// Encodes a nonempty string; capacity errors propagate from the encoder.
  factory KDQrMatrix.encode(
    String data, {
    KDQrErrorCorrection errorCorrection = KDQrErrorCorrection.high,
  }) {
    if (data.isEmpty) {
      throw ArgumentError.value(data, 'data', 'Must not be empty.');
    }
    final image = QrImage(QrCode.fromData(
      data: data,
      errorCorrectLevel: errorCorrection.value,
    ));
    final n = image.moduleCount;
    return KDQrMatrix._(
      n,
      List<bool>.generate(n * n, (i) => image.isDark(i ~/ n, i % n),
          growable: false),
      _functionMask(n),
    );
  }

  /// Number of modules on each edge (excluding quiet zone).
  final int size;
  final List<bool> _dark;
  final List<bool> _functional;

  /// QR version (1–40).
  int get version => (size - 17) ~/ 4;

  int _index(int row, int column) {
    if (row < 0 || row >= size || column < 0 || column >= size) {
      throw RangeError('Module ($row, $column) outside $size × $size');
    }
    return row * size + column;
  }

  /// Returns whether a module is dark.
  bool isDark(int row, int column) => _dark[_index(row, column)];

  /// Returns true for protected QR structural modules (and a few neighbors).
  bool isFunctional(int row, int column) => _functional[_index(row, column)];

  static List<bool> _functionMask(int n) {
    final v = (n - 17) ~/ 4;
    final mask = List<bool>.filled(n * n, false);
    void rect(int row, int col, int h, int w) {
      for (var r = row; r < row + h; r++) {
        for (var c = col; c < col + w; c++) {
          if (r >= 0 && r < n && c >= 0 && c < n) {
            mask[r * n + c] = true;
          }
        }
      }
    }

    // Finder patterns, separators, both format bands and fixed dark module.
    rect(0, 0, 9, 9);
    rect(0, n - 8, 9, 8);
    rect(n - 8, 0, 8, 9);
    // Timing and version information.
    rect(6, 0, 1, n);
    rect(0, 6, n, 1);
    if (v >= 7) {
      rect(0, n - 11, 6, 3);
      rect(n - 11, 0, 3, 6);
    }
    if (v >= 2) {
      final count = v ~/ 7 + 2;
      final step =
          v == 32 ? 26 : ((v * 4 + count * 2 + 1) ~/ (count * 2 - 2)) * 2;
      final centers = List<int>.generate(
          count, (i) => i == 0 ? 6 : n - 7 - (count - 1 - i) * step);
      for (var r = 0; r < count; r++) {
        for (var c = 0; c < count; c++) {
          if ((r == 0 && (c == 0 || c == count - 1)) ||
              (r == count - 1 && c == 0)) {
            continue;
          }
          rect(centers[r] - 2, centers[c] - 2, 5, 5);
        }
      }
    }
    return mask;
  }
}
