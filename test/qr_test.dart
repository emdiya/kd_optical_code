import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kd_optical_code/kd_optical_code.dart';
import 'package:qr/qr.dart';

void main() {
  test('matrix agrees with upstream encoder including UTF-8', () {
    for (final data in ['hello', 'សួស្តី 🌏', 'https://example.com']) {
      for (final level in KDQrErrorCorrection.values) {
        final matrix = KDQrMatrix.encode(data, errorCorrection: level);
        final original = QrImage(
            QrCode.fromData(data: data, errorCorrectLevel: level.value));
        expect(matrix.size, original.moduleCount);
        for (var r = 0; r < matrix.size; r++) {
          for (var c = 0; c < matrix.size; c++) {
            expect(matrix.isDark(r, c), original.isDark(r, c));
          }
        }
      }
    }
  });

  test('protected modules and bounds', () {
    final qr = KDQrMatrix.encode('a');
    expect(qr.version, 1);
    expect(qr.isFunctional(0, 0), isTrue);
    expect(qr.isFunctional(6, 12), isTrue);
    expect(qr.isFunctional(12, 6), isTrue);
    expect(qr.isFunctional(qr.size - 8, 8), isTrue);
    expect(qr.isFunctional(10, 10), isFalse);
    expect(() => qr.isDark(-1, 0), throwsRangeError);
    expect(() => KDQrMatrix.encode(''), throwsArgumentError);
  });

  test('alignment and version blocks are protected', () {
    final qr = KDQrMatrix.encode(List.filled(250, 'A').join());
    expect(qr.version, greaterThanOrEqualTo(7));
    for (var r = qr.size - 9; r <= qr.size - 5; r++) {
      for (var c = qr.size - 9; c <= qr.size - 5; c++) {
        expect(qr.isFunctional(r, c), isTrue);
      }
    }
    expect(qr.isFunctional(0, qr.size - 11), isTrue);
    expect(qr.isFunctional(qr.size - 11, 0), isTrue);
  });

  test('SVG geometry, quiet zone, and validation', () {
    final svg = KDOpticalCodeExporter.toSvg(
        data: 'a', mode: KDOpticalCodeMode.particle);
    expect(svg, contains('viewBox="0 0 29 29"'));
    expect(svg, contains('<rect x="4" y="4"'));
    expect(svg, contains('<circle'));
    expect(svg, isNot(contains('<script')));
    expect(KDOpticalCodeExporter.toSvg(data: 'a'), isNot(contains('<circle')));
    expect(
        () => KDOpticalCodeExporter.toSvg(
            data: 'a', foregroundColor: Colors.white),
        throwsArgumentError);
    expect(
        () => KDOpticalCodeExporter.toSvg(
            data: 'a', mode: KDOpticalCodeMode.optical),
        throwsArgumentError);
  });

  testWidgets('QR widgets render and accept changed payload', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: KDQrCode(data: 'one')));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const MaterialApp(home: KDParticleQr(data: 'two')));
    expect(tester.takeException(), isNull);
  });
}
