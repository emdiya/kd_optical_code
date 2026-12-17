import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:kd_optical_code/kd_optical_code.dart';

void main() {
  testWidgets('PNG export has correct dimensions and signature',
      (tester) async {
    await tester.runAsync(() async {
      final bytes = await KDOpticalCodeExporter.toPng(data: 'hello', size: 512);
      expect(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 512);
      expect(frame.image.height, 512);
      frame.image.dispose();
      codec.dispose();
    });
  });

  testWidgets('export independent decoder fixtures', (tester) async {
    final path = Platform.environment['KD_QR_FIXTURE_DIR'];
    if (path == null) return;
    await tester.runAsync(() async {
      final dir = Directory(path)..createSync(recursive: true);
      final payloads = [
        'https://example.com',
        'សួស្តី 🌏',
        List.filled(180, 'abc123').join()
      ];
      for (var i = 0; i < payloads.length; i++) {
        for (final mode in [
          KDOpticalCodeMode.standard,
          KDOpticalCodeMode.particle
        ]) {
          final prefix = '${dir.path}/${mode.name}-$i';
          final bytes = await KDOpticalCodeExporter.toPng(
              data: payloads[i], mode: mode, size: 1024);
          File('$prefix.png').writeAsBytesSync(bytes);
          File('$prefix.txt').writeAsStringSync(payloads[i]);
        }
      }
    });
  });
}
