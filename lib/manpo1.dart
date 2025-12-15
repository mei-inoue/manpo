import 'package:flutter/material.dart';

class ManpoKeiPage extends StatefulWidget {
  const ManpoKeiPage({super.key});

  @override
  State<ManpoKeiPage> createState() => _ManpoKeiState();
}

class _ManpoKeiState extends State<ManpoKeiPage> {
  // ===== 表示する値 =====
  double x = 0.0;
  double y = 0.0;
  double z = 0.0;
  double m = 0.0;

  bool running = false; // 計測中かどうか

  // ===== 操作 =====
  void start() {
    setState(() {
      running = true;
      x = 1.0;
      y = 2.0;
      z = 3.0;
      m = 3.7;
    });
  }

  void stop() {
    setState(() {
      running = false;
    });
  }

  void reset() {
    setState(() {
      running = false;
      x = 0.0;
      y = 0.0;
      z = 0.0;
      m = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐧 スマホで万歩計 🐾'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== ボタン行 =====
            Row(
              children: [
                OutlinedButton(
                  onPressed: start,
                  child: const Text('開始'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: reset,
                  child: const Text('リセット'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: stop,
                  child: const Text('停止'),
                ),
                const SizedBox(width: 12),
                Text(running ? '計測中' : '停止中'),
              ],
            ),

            const SizedBox(height: 16),

            // ===== センサー表示 =====
            _line('↔️ x', x),
            _line('↕️ y', y),
            _line('⤵️ z', z),
            _line('📐 m', m),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label),
          ),
          Text(
            value.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
