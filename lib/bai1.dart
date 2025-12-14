import 'package:flutter/material.dart';

class Bai1Classroom extends StatelessWidget {
  const Bai1Classroom({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'Danh sách lớp học',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ClassroomCard(
            title: 'XML và ứng dụng - Nhóm 1',
            subtitle: '2025-2026.1.TIN4583.001',
            students: 58,
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
          ClassroomCard(
            title: 'Lập trình ứng dụng cho thiết bị di động',
            subtitle: '2025-2026.1.TIN4403.006',
            students: 55,
            colors: [Color(0xFFFF9966), Color(0xFFFF5E62)],
          ),
          ClassroomCard(
            title: 'Lập trình ứng dụng cho thiết bị di động',
            subtitle: '2025-2026.1.TIN4403.005',
            students: 52,
            colors: [Color(0xFF56AB2F), Color(0xFFA8E063)],
          ),
          ClassroomCard(
            title: 'Lập trình ứng dụng cho thiết bị di động',
            subtitle: '2025-2026.1.TIN4403.004',
            students: 50,
            colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
          ),
        ],
      ),
    );
  }
}

class ClassroomCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int students;
  final List<Color> colors;

  const ClassroomCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.students,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.school, color: Colors.white),
                Spacer(),
                Icon(Icons.more_horiz, color: Colors.white),
              ],
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.people, size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  '$students sinh viên',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
