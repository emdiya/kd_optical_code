import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kd_optical_code/kd_optical_code.dart';

void main() {
  test('config validation and value equality', () {
    const config = KDOpticalCodeConfig();
    expect(config.copyWith(), config);
    expect(config.copyWith(particleCount: 400).particleCount, 400);
    expect(() => config.copyWith(animationSpeed: double.nan).validate(),
        throwsArgumentError);
    expect(() => config.copyWith(particleCount: 5001).validate(),
        throwsArgumentError);
  });

  test('controller state, revision, validation and disposal', () {
    final controller = KDOpticalCodeController();
    var notices = 0;
    controller.addListener(() => notices++);
    controller.pause();
    controller.pause();
    controller.setSpeed(2);
    controller.reset();
    expect(controller.isPlaying, isFalse);
    expect(controller.speed, 2);
    expect(controller.resetRevision, 1);
    expect(notices, 3);
    expect(() => controller.setSpeed(-1), throwsArgumentError);
    controller.dispose();
    expect(controller.play, throwsStateError);
  });

  testWidgets('animation mounts, updates and disposes', (tester) async {
    final controller = KDOpticalCodeController();
    await tester.pumpWidget(MaterialApp(
        home: KDOpticalSphere(
      controller: controller,
      config: const KDOpticalCodeConfig(particleCount: 100),
    )));
    await tester.pump(const Duration(milliseconds: 100));
    controller.pause();
    await tester.pump();
    controller.reset();
    controller.play();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('reduced motion does not continuously schedule frames',
      (tester) async {
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: Directionality(
          textDirection: TextDirection.ltr,
          child:
              KDOpticalSphere(config: KDOpticalCodeConfig(particleCount: 32))),
    ));
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
