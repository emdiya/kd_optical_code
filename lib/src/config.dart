import 'package:flutter/material.dart';

/// Supported display modes. Optical mode contains no machine-readable data.
enum KDOpticalCodeMode { standard, particle, optical }

/// Visual settings for optical sphere rendering.
@immutable
class KDOpticalCodeConfig {
  /// Creates a visual configuration. Invalid values are rejected at use time.
  const KDOpticalCodeConfig({
    this.primaryColor = const Color(0xFF1265B9),
    this.secondaryColor = const Color(0xFF64D2FF),
    this.backgroundColor = Colors.white,
    this.particleCount = 2000,
    this.particleSize = 1.2,
    this.animationSpeed = 0.4,
    this.rotationSpeed = 0.3,
    this.waveIntensity = 0.08,
    this.glowIntensity = 0.2,
    this.enableAnimation = true,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final int particleCount;
  final double particleSize;
  final double animationSpeed;
  final double rotationSpeed;
  final double waveIntensity;
  final double glowIntensity;
  final bool enableAnimation;

  /// Blue, dimensional particle visualization.
  static const blue = KDOpticalCodeConfig();

  /// Alias for the blue optical visualization preset.
  static const appleInspired = blue;

  /// Dark background visualization; not a QR color preset.
  static const dark = KDOpticalCodeConfig(
    primaryColor: Color(0xFF329BFF),
    secondaryColor: Color(0xFF86E4FF),
    backgroundColor: Color(0xFF101827),
  );

  /// Rejects unsupported and non-finite numeric settings in release builds.
  void validate() {
    if (particleCount < 1 || particleCount > 5000) {
      throw ArgumentError.value(particleCount, 'particleCount', '1–5000');
    }
    void range(double value, double min, double max, String name) {
      if (!value.isFinite || value < min || value > max) {
        throw ArgumentError.value(value, name, 'Expected $min–$max');
      }
    }

    range(particleSize, 0.1, 4, 'particleSize');
    range(animationSpeed, 0, 4, 'animationSpeed');
    range(rotationSpeed, 0, 4, 'rotationSpeed');
    range(waveIntensity, 0, 0.25, 'waveIntensity');
    range(glowIntensity, 0, 1, 'glowIntensity');
  }

  /// Returns a configuration with selected settings replaced.
  KDOpticalCodeConfig copyWith({
    Color? primaryColor,
    Color? secondaryColor,
    Color? backgroundColor,
    int? particleCount,
    double? particleSize,
    double? animationSpeed,
    double? rotationSpeed,
    double? waveIntensity,
    double? glowIntensity,
    bool? enableAnimation,
  }) =>
      KDOpticalCodeConfig(
        primaryColor: primaryColor ?? this.primaryColor,
        secondaryColor: secondaryColor ?? this.secondaryColor,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        particleCount: particleCount ?? this.particleCount,
        particleSize: particleSize ?? this.particleSize,
        animationSpeed: animationSpeed ?? this.animationSpeed,
        rotationSpeed: rotationSpeed ?? this.rotationSpeed,
        waveIntensity: waveIntensity ?? this.waveIntensity,
        glowIntensity: glowIntensity ?? this.glowIntensity,
        enableAnimation: enableAnimation ?? this.enableAnimation,
      );

  @override
  bool operator ==(Object other) =>
      other is KDOpticalCodeConfig &&
      primaryColor == other.primaryColor &&
      secondaryColor == other.secondaryColor &&
      backgroundColor == other.backgroundColor &&
      particleCount == other.particleCount &&
      particleSize == other.particleSize &&
      animationSpeed == other.animationSpeed &&
      rotationSpeed == other.rotationSpeed &&
      waveIntensity == other.waveIntensity &&
      glowIntensity == other.glowIntensity &&
      enableAnimation == other.enableAnimation;

  @override
  int get hashCode => Object.hash(
      primaryColor,
      secondaryColor,
      backgroundColor,
      particleCount,
      particleSize,
      animationSpeed,
      rotationSpeed,
      waveIntensity,
      glowIntensity,
      enableAnimation);
}
