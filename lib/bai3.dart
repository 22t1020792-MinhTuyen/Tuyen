import 'dart:async';
import 'package:flutter/material.dart';

class Bai3State extends StatelessWidget {
  const Bai3State({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
            ),
          ),
          title: const Text(
            'Quản lý State',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.timer), text: 'Thời gian'),
              Tab(icon: Icon(Icons.exposure_plus_1), text: 'Đếm số'),
              Tab(icon: Icon(Icons.palette), text: 'Màu nền'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            CountdownPage(),
            CounterPage(),
            ColorChangerPage(),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// ⏱ 1. ĐẾM THỜI GIAN
//////////////////////////////////////////////////////////////////////////////
class CountdownPage extends StatefulWidget {
  const CountdownPage({super.key});

  @override
  State<CountdownPage> createState() => _CountdownPageState();
}

class _CountdownPageState extends State<CountdownPage> {
  int seconds = 0;
  Timer? timer;
  bool running = false;

  void start() {
    if (running) return;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => seconds++);
    });
    setState(() => running = true);
  }

  void stop() {
    timer?.cancel();
    setState(() => running = false);
  }

  void reset() {
    timer?.cancel();
    setState(() {
      seconds = 0;
      running = false;
    });
  }

  String format(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF89F7FE), Color(0xFF66A6FF)],
        ),
      ),
      child: Center(
        child: Card(
          elevation: 10,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 60, color: Colors.blue),
                const SizedBox(height: 16),
                Text(
                  format(seconds),
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: running ? stop : start,
                      icon: Icon(running ? Icons.pause : Icons.play_arrow),
                      label: Text(running ? 'Dừng' : 'Bắt đầu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            running ? Colors.red : Colors.green,
                        shape: const StadiumBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                      style: ElevatedButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 🔢 2. ĐẾM SỐ
//////////////////////////////////////////////////////////////////////////////
class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int value = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFDF6EC),
      child: Center(
        child: Card(
          elevation: 8,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'GIÁ TRỊ',
                  style: TextStyle(
                    letterSpacing: 2,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _roundButton(Icons.remove, Colors.red, () {
                      setState(() => value--);
                    }),
                    const SizedBox(width: 16),
                    _roundButton(Icons.refresh, Colors.grey, () {
                      setState(() => value = 0);
                    }),
                    const SizedBox(width: 16),
                    _roundButton(Icons.add, Colors.green, () {
                      setState(() => value++);
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundButton(
      IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Icon(icon),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 🎨 3. ĐỔI MÀU NỀN
//////////////////////////////////////////////////////////////////////////////
class ColorChangerPage extends StatefulWidget {
  const ColorChangerPage({super.key});

  @override
  State<ColorChangerPage> createState() => _ColorChangerPageState();
}

class _ColorChangerPageState extends State<ColorChangerPage> {
  int index = 0;

  final List<Map<String, dynamic>> colors = [
    {'name': 'Mint', 'color': Color(0xFFB2F7EF)},
    {'name': 'Sky', 'color': Color(0xFFA0C4FF)},
    {'name': 'Peach', 'color': Color(0xFFFFADAD)},
    {'name': 'Lavender', 'color': Color(0xFFD0BFFF)},
    {'name': 'Sunshine', 'color': Color(0xFFFFE066)},
    {'name': 'Coral', 'color': Color(0xFFFF8FAB)},
    {'name': 'Ocean', 'color': Color(0xFF72EFDD)},
    {'name': 'Stone', 'color': Color(0xFFCED4DA)},
  ];

  @override
  Widget build(BuildContext context) {
    final current = colors[index];

    return Container(
      color: current['color'],
      child: Center(
        child: Card(
          elevation: 6,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.palette, size: 50),
                const SizedBox(height: 12),
                Text(
                  current['name'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      index = (index + 1) % colors.length;
                    });
                  },
                  icon: const Icon(Icons.color_lens),
                  label: const Text('Đổi màu'),
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => index = 0),
                  child: const Text('Về màu mặc định'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
