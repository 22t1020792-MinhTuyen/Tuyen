import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

//////////////////////////////////////////////////////////////////////////////
///  BÀI 7 – LOGIN & FULL PROFILE (TOKEN + USERS API)
//////////////////////////////////////////////////////////////////////////////
class Bai7LoginProfile extends StatefulWidget {
  const Bai7LoginProfile({super.key});

  @override
  State<Bai7LoginProfile> createState() => _Bai7LoginProfileState();
}

class _Bai7LoginProfileState extends State<Bai7LoginProfile> {
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  String? errorMessage;
  bool _isPasswordVisible = false;

  /// ✅ TÀI KHOẢN MẪU (Sử dụng trực tiếp cho demo)
  final String correctUsername = 'emilys';
  final String correctPassword = 'emilyspass';

  /// ✅ ACCESS TOKEN (Token hợp lệ từ dummyjson cho 'emilys')
  // Lưu ý: Token JWT thường có thời gian hết hạn (exp), 
  // nên cần kiểm tra xem token này còn hoạt động không.
  final String accessToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MSwidXNlcm5hbWUiOiJlbWlseXMiLCJlbWFpbCI6ImVtaWx5LmpvaG5zb25AeC5kdW1teWpzb24uY29tIiwiZmlyc3ROYW1lIjoiRW1pbHkiLCJsYXN0TmFtZSI6IkpvaG5zb24iLCJnZW5kZXIiOiJmZW1hbGUiLCJpbWFnZSI6Imh0dHBzOi8vZHVtbXlqc29uLmNvbS9pY29uL2VtaWx5cy8xMjgiLCJpYXQiOjE3NjU3MTkyMzIsImV4cCI6MTc2NTcyMjgzMn0.hcPbPn0jdngakfXOvPtR3PlfN6lkeDptgD-j0vAsup4';

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    /// 🔒 BƯỚC 0: CHECK USER + PASS (Demo - Trong thực tế sẽ gọi API)
    if (usernameCtrl.text != correctUsername ||
        passwordCtrl.text != correctPassword) {
      setState(() {
        errorMessage = 'Tên đăng nhập hoặc mật khẩu không đúng.';
        loading = false;
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final dio = Dio();

      /// 1️⃣ XÁC THỰC TOKEN & LẤY USER ID
      final authRes = await dio.get(
        'https://dummyjson.com/auth/me',
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      final int userId = authRes.data['id'];

      /// 2️⃣ LẤY FULL PROFILE
      final userRes =
          await dio.get('https://dummyjson.com/users/$userId');

      // Chuyển sang màn hình Profile và xóa các màn hình cũ (pushReplacement)
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ProfilePage(profile: userRes.data),
          ),
        );
      }
    } on DioException catch (e) {
      setState(() {
        errorMessage = e.response?.data['message'] ?? 'Lỗi kết nối API';
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Đã xảy ra lỗi không xác định.';
      });
    }

    setState(() => loading = false);
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.deepPurple;

    return Scaffold(
      backgroundColor: primaryColor.shade50,
      appBar: AppBar(
        title: const Text('Đăng nhập Hệ thống',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// 📌 HEADER ICON
                    Icon(Icons.lock_person, size: 70, color: primaryColor),
                    const SizedBox(height: 16),
                    const Text(
                      'Chào mừng!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// 👤 USERNAME FIELD
                    TextFormField(
                      controller: usernameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tên đăng nhập',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10))),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Vui lòng nhập Username' : null,
                    ),
                    const SizedBox(height: 16),

                    /// 🔑 PASSWORD FIELD
                    TextFormField(
                      controller: passwordCtrl,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        border: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10))),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? 'Vui lòng nhập Mật khẩu' : null,
                    ),

                    const SizedBox(height: 24),
                    
                    /// ❌ ERROR MESSAGE
                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),

                    /// 🟢 LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: loading ? null : login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 3),
                              )
                            : const Text('Đăng nhập',
                                style: TextStyle(fontSize: 16)),
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      'Tài khoản Demo:\nUsername: emilys | Password: emilyspass',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13,
                          color: primaryColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 👤 FULL PROFILE PAGE - Thiết kế lại
//////////////////////////////////////////////////////////////////////////////
class ProfilePage extends StatelessWidget {
  final Map<String, dynamic> profile;

  const ProfilePage({super.key, required this.profile});

  // Widget hiển thị một mục chi tiết
  Widget _buildProfileItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.deepPurple.shade400, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Xử lý dữ liệu phức tạp
    final address =
        '${profile['address']['address']}, ${profile['address']['city']}, ${profile['address']['state']}';
    final company =
        '${profile['company']['title']} tại ${profile['company']['name']}';
    
    // Tên đầy đủ
    final fullName = '${profile['firstName']} ${profile['lastName']}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Hồ Sơ Cá Nhân',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Đăng xuất',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            /// 🚀 HEADER & AVATAR
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.deepPurple,
                      backgroundImage: NetworkImage(profile['image']),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      fullName,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '@${profile['username']}',
                      style: TextStyle(
                          fontSize: 16, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),

            /// 📋 CONTACT INFORMATION
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Thông tin cơ bản',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const Divider(height: 20, thickness: 1),
                  _buildProfileItem(
                      'Email', profile['email'], Icons.email_outlined),
                  _buildProfileItem(
                      'Số điện thoại', profile['phone'], Icons.phone_android),
                  _buildProfileItem('Giới tính',
                      profile['gender'].toUpperCase(), Icons.person_outline),
                  _buildProfileItem(
                      'Tuổi', profile['age'].toString(), Icons.cake_outlined),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 💼 COMPANY & LOCATION
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Công việc & Địa chỉ',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const Divider(height: 20, thickness: 1),
                  _buildProfileItem(
                      'Chức danh', company, Icons.work_outline),
                  _buildProfileItem('Phòng ban',
                      profile['company']['department'], Icons.business_center_outlined),
                  _buildProfileItem(
                      'Trường học', profile['university'], Icons.school_outlined),
                  _buildProfileItem(
                      'Địa chỉ', address, Icons.location_on_outlined),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}