import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:js_interop';
import 'package:js/js.dart';

/// window.ManpoKei を参照
@JS('ManpoKei')
external JSObject get _jsManpo;

/// JS API を拡張
extension ManpoKeiJsApi on JSObject {
  external JSPromise requestMotionPermission();
  external void startMotion(JSFunction onData);
  external void stopMotion();
}

class ManpoKeiPage extends StatefulWidget {
  const ManpoKeiPage({super.key});

  @override
  State<ManpoKeiPage> createState() => _ManpoKeiState();
}

class _ManpoKeiState extends State<ManpoKeiPage> {
  late final JSObject _manpo;

  @override
  void initState() {
    super.initState();
    _manpo = _jsManpo;
  }

  // ===== 表示する値 =====
  double x = 0, y = 0, z = 0, m = 0;
  bool running = false;
  int steps = 0;
  int elapsedSec = 0;

  // ===== 歩数判定 =====
  static double threshold = 1.2;
  static const int minIntervalMs = 300;

  double _ema = 0;
  double _diffPrev = 0;
  int _lastStep = 0;

  int _lastUi = 0;
  final int uiFps = 33;

  // ===== 開始 =====
  Future<void> start() async {
    if (running) return;

    await _manpo.requestMotionPermission().toDart;

    final startMs = DateTime.now().millisecondsSinceEpoch;

    setState(() {
      running = true;
      elapsedSec = 0;
    });

    _manpo.startMotion(
      ((num ax, num ay, num az, num t) {
        _onMotion(ax, ay, az, t, startMs);
      }).toJS,
    );
  }

  // ===== 停止 =====
  void stop() {
    _manpo.stopMotion();
    setState(() => running = false);
  }

  // ===== リセット =====
  void reset() {
    setState(() {
      steps = 0;
      x = y = z = m = 0;
      _ema = 0;
      _diffPrev = 0;
      _lastStep = 0;
      elapsedSec = 0;
    });
  }

  // ===== センサー処理 =====
  void _onMotion(num ax, num ay, num az, num t, int startMs) {
    final now = t.toInt();
    final dx = ax.toDouble();
    final dy = ay.toDouble();
    final dz = az.toDouble();
    final mm = sqrt(dx * dx + dy * dy + dz * dz);

    _ema = 0.9 * _ema + 0.1 * mm;
    final diff = mm - _ema;

    if (_diffPrev <= threshold &&
        diff > threshold &&
        now - _lastStep > minIntervalMs) {
      steps++;
      _lastStep = now;
    }
    _diffPrev = diff;

    if (now - _lastUi >= uiFps) {
      _lastUi = now;
      setState(() {
        x = dx;
        y = dy;
        z = dz;
        m = mm;
        elapsedSec = ((now - startMs) / 1000).floor();
      });
    }
  }

  @override
  void dispose() {
    _manpo.stopMotion();
    super.dispose();
  }

  // ===== UI =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('万歩計')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line('👟歩数', '$steps [歩]'),
            _line('⌛時間', '$elapsedSec [秒]'),
            const Divider(),
            _line('↔️ x', x.toStringAsFixed(2)),
            _line('↕️ y', y.toStringAsFixed(2)),
            _line('⬆️ z', z.toStringAsFixed(2)),
            _line('📐 |a|', m.toStringAsFixed(2)),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: running ? null : start,
                  child: const Text('開始'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: running ? stop : null,
                  child: const Text('停止'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: reset,
                  child: const Text('リセット'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label)),
          Text(value),
        ],
      ),
    );
  }
}
