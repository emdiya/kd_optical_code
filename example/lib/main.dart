import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:kd_optical_code/kd_optical_code.dart';

void main() => runApp(const PlaygroundApp());

class PlaygroundApp extends StatelessWidget {
  const PlaygroundApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KD Optical Code',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1265B9)),
          useMaterial3: true,
        ),
        home: const Playground(),
      );
}

class Playground extends StatefulWidget {
  const Playground({super.key});
  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  final _text = TextEditingController(text: 'https://example.com');
  final _controller = KDOpticalCodeController();
  KDOpticalCodeMode _mode = KDOpticalCodeMode.particle;
  KDOpticalCodeConfig _config = KDOpticalCodeConfig.blue;
  KDQrErrorCorrection _level = KDQrErrorCorrection.high;
  Uint8List? _png;
  String? _svg;
  String? _error;
  bool _busy = false;
  bool _scanDetected = false;
  int _revision = 0;

  bool get _optical => _mode == KDOpticalCodeMode.optical;

  void _change(VoidCallback update) {
    setState(() {
      update();
      _revision++;
      _png = null;
      _svg = null;
      _error = null;
    });
  }

  Future<void> _export() async {
    final revision = _revision;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = _text.text;
      final mode = _mode;
      final color = _config.primaryColor;
      final level = _level;
      final png = await KDOpticalCodeExporter.toPng(
          data: data,
          mode: mode,
          foregroundColor: color,
          errorCorrection: level);
      final svg = KDOpticalCodeExporter.toSvg(
          data: data,
          mode: mode,
          foregroundColor: color,
          errorCorrection: level);
      if (mounted && revision == _revision) {
        setState(() {
          _png = png;
          _svg = svg;
        });
      }
    } catch (e) {
      if (mounted && revision == _revision) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _handleScannerDetection(String value) {
    if (value.isEmpty) return;
    setState(() => _scanDetected = true);
    _controller.signalScanDetected();
  }

  Widget _preview() {
    if (_optical) {
      return KDOpticalSphere(
          size: 320, config: _config, controller: _controller);
    }
    try {
      KDQrMatrix.encode(_text.text, errorCorrection: _level);
      return KDOpticalCode(
        mode: _mode,
        data: _text.text,
        size: 320,
        config: _config.copyWith(backgroundColor: Colors.white),
        errorCorrection: _level,
      );
    } catch (_) {
      return const SizedBox(
          height: 240,
          child: Center(
              child: Text('Enter a nonempty payload within QR capacity.')));
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('KD Optical Code')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<KDOpticalCodeMode>(
                  segments: const [
                    ButtonSegment(
                        value: KDOpticalCodeMode.standard, label: Text('QR')),
                    ButtonSegment(
                        value: KDOpticalCodeMode.particle,
                        label: Text('Particle')),
                    ButtonSegment(
                        value: KDOpticalCodeMode.optical,
                        label: Text('Sphere')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => _change(() => _mode = s.first),
                ),
                const SizedBox(height: 16),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      Center(child: _preview()),
                      const SizedBox(height: 8),
                      Text(_optical
                          ? 'Decorative animation · no encoded data'
                          : 'Static QR · verify with an independent scanner'),
                    ]),
                  ),
                ),
                const SizedBox(height: 16),
                if (!_optical) ...[
                  TextField(
                      controller: _text,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          labelText: 'Payload', border: OutlineInputBorder()),
                      onChanged: (_) => _change(() {})),
                  DropdownButton<KDQrErrorCorrection>(
                    value: _level,
                    isExpanded: true,
                    items: KDQrErrorCorrection.values
                        .map((level) => DropdownMenuItem(
                            value: level,
                            child: Text('Error correction: ${level.name}')))
                        .toList(),
                    onChanged: (level) {
                      if (level != null) _change(() => _level = level);
                    },
                  ),
                  FilledButton.icon(
                    onPressed: _busy ? null : _export,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text('Generate PNG and SVG'),
                  ),
                ] else ...[
                  FilledButton.icon(
                    onPressed: () => _handleScannerDetection(_text.text),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Simulate scanner detection'),
                  ),
                  if (_scanDetected)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('QR detected · sphere reacted'),
                    ),
                  Text('Particles: ${_config.particleCount}'),
                  Slider(
                      value: _config.particleCount.toDouble(),
                      min: 400,
                      max: 5000,
                      divisions: 46,
                      onChanged: (v) => _change(() => _config =
                          _config.copyWith(particleCount: v.round()))),
                  Text('Speed: ${_config.animationSpeed.toStringAsFixed(2)}'),
                  Slider(
                      value: _config.animationSpeed,
                      min: 0,
                      max: 2,
                      onChanged: (v) => _change(
                          () => _config = _config.copyWith(animationSpeed: v))),
                  Wrap(spacing: 8, children: [
                    OutlinedButton(
                        onPressed: _controller.play, child: const Text('Play')),
                    OutlinedButton(
                        onPressed: _controller.pause,
                        child: const Text('Pause')),
                    OutlinedButton(
                        onPressed: _controller.reset,
                        child: const Text('Reset phase')),
                    OutlinedButton(
                        onPressed: () => _change(() => _config =
                            _config.copyWith(
                                backgroundColor:
                                    _config.backgroundColor == Colors.white
                                        ? const Color(0xFF101827)
                                        : Colors.white)),
                        child: const Text('Toggle background')),
                  ]),
                ],
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  for (final entry in const {
                    'Blue': Color(0xFF1265B9),
                    'Emerald': Color(0xFF067A56),
                    'Purple': Color(0xFF6333AE),
                    'Red': Color(0xFFB91C1C),
                    'Black': Colors.black,
                  }.entries)
                    ChoiceChip(
                        label: Text(entry.key),
                        selected: _config.primaryColor == entry.value,
                        onSelected: (_) => _change(() => _config =
                            _config.copyWith(primaryColor: entry.value))),
                ]),
                if (_error != null)
                  Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                if (_png != null) ...[
                  const SizedBox(height: 16),
                  Text('PNG preview · ${_png!.length} bytes'),
                  Center(child: Image.memory(_png!, width: 240)),
                ],
                if (_svg != null) ...[
                  const SizedBox(height: 8),
                  const Text('SVG source (select and copy)'),
                  SelectableText(_svg!, maxLines: 6),
                ],
              ],
            ),
          ),
        ),
      );
}
