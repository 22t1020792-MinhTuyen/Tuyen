import 'package:flutter/material.dart';

import 'bai1.dart';
import 'bai2.dart';
import 'bai3.dart';
import 'bai4.dart';
import 'bai5.dart';
import 'bai6.dart';
import 'bai7.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MinhTuyen',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 🏠 HOME PAGE
//////////////////////////////////////////////////////////////////////////////
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Assignments'),
        centerTitle: true,
      ),

      /// ☰ MENU
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xff2c3e50),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child:
                        Icon(Icons.person, size: 42, color: Colors.indigo),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Đặng Thị Minh Tuyền',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '22T1020792',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                children: [
                  _drawerItem(
                    context,
                    icon: Icons.class_,
                    title: 'Bài 1: Classroom',
                    page: const Bai1Classroom(),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.hotel,
                    title: 'Bài 2: Hotel',
                    page: const Bai2KhachSan(),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.sync,
                    title: 'Bài 3: State Demo',
                    page: const Bai3State(),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.login,
                    title: 'Bài 4: Auth',
                    page: const Bai4AuthForm(), // ❗ KHÔNG có MaterialApp bên trong
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.shopping_cart,
                    title: 'Bài 5: Product API',
                    page: const Bai5SanPhamAPI(),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.article,
                    title: 'Bài 6: News API',
                    page: const Bai6NewsAPI(),
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.account_circle,
                    title: 'Bài 7: Profile API',
                    page: const Bai7LoginProfile(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      /// 👨‍🎓 TRANG CHÍNH
      body: const StudentInfoPage(),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigo),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // đóng drawer
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 👨‍🎓 STUDENT INFO PAGE
//////////////////////////////////////////////////////////////////////////////
class StudentInfoPage extends StatelessWidget {
  const StudentInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.indigo,
            child: Icon(Icons.school, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'STUDENT INFORMATION',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Họ tên'),
                  subtitle: Text('Đặng Thị Minh Tuyền'),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.badge),
                  title: Text('Mã sinh viên'),
                  subtitle: Text('22T1020792'),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.class_),
                  title: Text('Lớp'),
                  subtitle: Text('CNTT K46-A'),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.book),
                  title: Text('Môn học'),
                  subtitle:
                      Text('Lập trình ứng dụng cho các thiết bị di động'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
