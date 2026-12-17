# KD Optical Code

Version 0.1.0 · Flutter package · MIT

A lightweight QR rendering and optical visualization toolkit from KD Digital.
Render standard QR codes, style data modules as circular particles, or display
a rotating, depth-shaded blue particle sphere with no encoded data.

> **Important:** the sphere is a decorative, independently designed visualization,
> not an Apple pairing code, barcode, scanner, encryption or authentication
> technology. Particle QR compatibility is a design goal and requires independent
> decoder and physical-device tests before production use.

## Status

Source release candidate; not published. See [VERIFICATION.md](VERIFICATION.md)
for what has and has not been verified. The package does not require camera,
networking, platform plugins, a backend or state management dependencies.

| Feature | Standard | Particle | Sphere |
|---|---|---|---|
| Encoded data | Yes | Yes | No |
| Fixed QR structural modules | Yes | Yes | N/A |
| PNG / SVG export | Yes | Yes | No |
| Animation | No | No | Yes |
| Standard scanner compatibility | Intended | Requires validation | No |

## Local installation

Unzip this project, then add a path dependency in your app:

```yaml
dependencies:
  kd_optical_code:
    path: ../kd_optical_code
```

Run `flutter pub get`. After the package is actually published, the dependency
can instead be `kd_optical_code: ^0.1.0`.

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:kd_optical_code/kd_optical_code.dart';

// Standard QR
const KDQrCode(data: 'https://example.com', size: 240);

// Particle QR
const KDParticleQr(
  data: 'https://example.com',
  size: 280,
  foregroundColor: Color(0xFF1265B9),
  errorCorrection: KDQrErrorCorrection.high,
  dotScale: 0.95,
);

// Decorative particle sphere
const KDOpticalSphere(
  size: 320,
  config: KDOpticalCodeConfig.blue,
);

// Unified widget (omit data for optical mode)
const KDOpticalCode(
  data: 'https://example.com',
  mode: KDOpticalCodeMode.particle,
);
```

### Sphere customization and controls

```dart
final config = KDOpticalCodeConfig.blue.copyWith(
  particleCount: 1500,
  particleSize: 1.3,
  animationSpeed: 0.6,
  rotationSpeed: 0.4,
  waveIntensity: 0.1,
);

final controller = KDOpticalCodeController();
// In your widget tree:
KDOpticalSphere(config: config, controller: controller);

// From button callbacks:
controller.pause();
controller.play();
controller.setSpeed(0.8);
controller.reset();
// Dispose only after all attached spheres unmount.
controller.dispose();
```

The sphere uses a seeded Fibonacci-inspired distribution with interior points,
perspective, wave motion, depth-based color and soft halo dots. A Ticker drives
painting without rebuilding Flutter widgets each frame. Playback observes
app lifecycle, TickerMode and MediaQuery.disableAnimations. Callers should
disable TickerMode for offscreen subtrees where needed.

### Configuration

| Field | Default | Allowed range |
|---|---|---|
| primaryColor | #1265B9 | Color |
| secondaryColor | #64D2FF | Color |
| backgroundColor | #FFFFFF | Color |
| particleCount | 2000 | 1–5000 |
| particleSize | 1.2 | 0.1–4 |
| animationSpeed | 0.4 | 0–4 |
| rotationSpeed | 0.3 | 0–4 |
| waveIntensity | 0.08 | 0–0.25 |
| glowIntensity | 0.2 | 0–1 |
| enableAnimation | true | bool |

Invalid numeric values throw ArgumentError. Sphere presets: blue, dark.
The controller supports multiple listeners; do not dispose it while a sphere
still uses it. Speed zero pauses without changing isPlaying. Reset sets the
phase to zero. The config's speed and controller multiplier combine.

### QR rendering rules

The matrix is encoded using the `qr` dependency. The particle renderer changes
only eligible dark **data/error correction modules** from squares to circles.
It conservatively protects finder/separators, timing, format information,
alignment patterns, version information and fixed dark module. The four-module
quiet zone remains blank; no decorative animation is placed on or near it.

QR colors must be fully opaque dark-on-light with a luminance contrast ratio of
at least 4.5:1 (a conservative renderer policy, not a scanning guarantee).
Dot scale is restricted to 0.85–1.0. A higher scale and standard black-on-white
are preferable if a scanner struggles. QR error correction cannot compensate for
arbitrary rendering changes. Use sufficient pixels per module and test the actual
screen, print size, camera, distance, density, color and payload. No inverted or
transparent QR backgrounds are offered for this release.

### Static exports

```dart
final png = await KDOpticalCodeExporter.toPng(
  data: 'https://example.com',
  mode: KDOpticalCodeMode.particle,
  size: 1024,
  foregroundColor: const Color(0xFF1265B9),
);

final svg = KDOpticalCodeExporter.toSvg(
  data: 'https://example.com',
  mode: KDOpticalCodeMode.particle,
);
```

PNG returns Uint8List and uses integer module geometry inside the requested
square image. Size is limited to 4096 px, with at least four pixels per module.
SVG returns inert, self-contained XML in module coordinates and includes no
payload as literal markup. The host application owns file saving/sharing;
the package avoids filesystem and permission dependencies.

## Example app

Use Flutter 3.27 or later (Dart 3.6+):

```sh
flutter pub get
cd example
flutter pub get
flutter run -d chrome
```

The included web runner requires a local browser. The playground covers
all three modes, payload editing, correction levels, theme controls,
animation controls, PNG preview and selectable SVG source.

To generate native example host projects from your own Flutter SDK, from the
package root run:

```sh
cd example
flutter create --platforms=android,ios,macos,windows,linux --project-name kd_optical_code_example .
flutter pub get
flutter run
```

Review generated files before committing; preserve the supplied lib/main.dart
and pubspec.yaml/path dependency. Native runner scaffolds are deliberately
not hand-written in this archive.

## Supported platforms

The core uses Flutter/Dart APIs, with no native plugin. Android, iOS, web,
macOS, Windows and Linux are intended targets, not verified compatibility
claims. Web/VM PNG rendering and browser behavior must be tested.

## Tests and release

```sh
flutter pub get
dart format lib test example/lib
flutter analyze --fatal-infos
flutter test --coverage
flutter pub publish --dry-run
```

Independent decoder round-trip (export six PNGs and compare the decoded payloads):

```sh
export KD_QR_FIXTURE_DIR="$(mktemp -d)"
flutter test test/export_test.dart
python3 -m venv /tmp/kdoc-check
source /tmp/kdoc-check/bin/activate
pip install pillow zxing-cpp
python tool/check_decode.py "$KD_QR_FIXTURE_DIR"
```

GitHub Actions runs tests, the independent decoder, web compilation and
publication dry-run on stable and the minimum Flutter series, subject to
availability of the runners and dependencies. See [RELEASE.md](RELEASE.md).

## Security and protocol

This package is not a secure pairing implementation and never creates or verifies
tokens. Keep secrets out of generic QR codes. Secure pairing belongs to a
separate authenticated backend and device authorization flow. The optical mode
does not implement or interoperate with Apple's proprietary pairing protocol.

## Roadmap

- 0.2: verified performance and rendering refinements.
- Separate scanner package: independent decoding and camera lifecycle.
- Future experimental circular optical protocol with shared Dart/TypeScript
  test vectors, only after a genuine encoder/decoder is implemented and validated.

MIT license. Apple is mentioned only as a visual inspiration; no affiliation
or interoperability is implied.
