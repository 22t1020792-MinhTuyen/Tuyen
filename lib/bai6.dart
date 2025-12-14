import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; 

class Bai6NewsAPI extends StatefulWidget {
  const Bai6NewsAPI({super.key});

  @override
  State<Bai6NewsAPI> createState() => _Bai6NewsAPIState();
}

class _Bai6NewsAPIState extends State<Bai6NewsAPI> {
  // Lưu ý: Key này có thể bị giới hạn sau một thời gian sử dụng
  final String apiKey = '12cce9d861ff448198b33eee4217dffc'; 
  List articles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    // Lấy tin tức tổng hợp từ Mỹ (US)
    final url = Uri.parse(
      'https://newsapi.org/v2/top-headlines?country=us&apiKey=$apiKey',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          // Lọc bỏ các bài báo có title, urlToImage hoặc description rỗng
          articles = (data['articles'] as List)
              .where((article) =>
                  article['title'] != null &&
                  article['urlToImage'] != null &&
                  article['description'] != null)
              .toList();
          loading = false;
        });
      } else {
        // Xử lý trường hợp lỗi API (ví dụ: API Key hết hạn)
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Lỗi tải tin tức: Mã trạng thái ${response.statusCode}')),
          );
        }
        setState(() => loading = false);
      }
    } catch (e) {
      // Xử lý lỗi mạng
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lỗi kết nối mạng.')),
        );
      }
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Thay đổi nền thành trắng
      appBar: AppBar(
        title: const Text(
          'Tin Tức Nóng Hổi',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0, // Bỏ đổ bóng AppBar
        centerTitle: false, // Căn lề trái cho tên ứng dụng
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: () {
              setState(() {
                loading = true;
                articles = [];
              });
              fetchNews();
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : articles.isEmpty
              ? const Center(
                  child: Text(
                    'Không có tin tức nào để hiển thị.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    return NewsCard(article: article);
                  },
                ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 📰 NEWS CARD - Thiết kế lại
//////////////////////////////////////////////////////////////////////////////
class NewsCard extends StatelessWidget {
  final dynamic article;

  const NewsCard({super.key, required this.article});

  // Hàm định dạng ngày giờ
  String formatDateTime(String? dateString) {
    if (dateString == null) return 'Không rõ thời gian';
    try {
      final dateTime = DateTime.parse(dateString);
      // Định dạng ngày giờ Việt Nam
      return DateFormat('dd/MM/yyyy HH:mm').format(dateTime.toLocal());
    } catch (e) {
      return 'Không rõ thời gian';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Đảm bảo các trường không null (đã lọc ở fetchNews, nhưng kiểm tra lại)
    final imageUrl = article['urlToImage'];
    final title = article['title'];
    final description = article['description'];
    final sourceName = article['source']['name'];
    final publishedAt = article['publishedAt'];

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NewsDetailPage(article: article),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Hero(
                tag: 'news_image_${article['url']}',
                child: Image.network(
                  imageUrl,
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 100,
                      width: 100,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 100,
                    width: 100,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            /// 📰 DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 📰 TITLE
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),

                  /// 📝 DESCRIPTION
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  /// 📌 SOURCE & TIME
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sourceName,
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        formatDateTime(publishedAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 📄 NEWS DETAIL PAGE - Thiết kế lại
//////////////////////////////////////////////////////////////////////////////
class NewsDetailPage extends StatelessWidget {
  final dynamic article;

  const NewsDetailPage({super.key, required this.article});

  // Hàm định dạng ngày giờ
  String formatDateTime(String? dateString) {
    if (dateString == null) return 'Không rõ thời gian';
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('HH:mm, dd/MM/yyyy').format(dateTime.toLocal());
    } catch (e) {
      return 'Không rõ thời gian';
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = article['title'] ?? 'Tiêu đề không có';
    final content = article['content'] ?? article['description'] ?? 'Không có nội dung chi tiết.';
    final imageUrl = article['urlToImage'];
    final sourceName = article['source']['name'] ?? 'Nguồn không xác định';
    final publishedAt = article['publishedAt'];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          sourceName,
          style: const TextStyle(
              color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGE
            if (imageUrl != null)
              Hero(
                tag: 'news_image_${article['url']}',
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ⏳ TIME & AUTHOR (Nếu có)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sourceName,
                        style: TextStyle(
                            color: Colors.blue.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        formatDateTime(publishedAt),
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  /// 📰 TITLE
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 15),

                  /// 📝 CONTENT
                  Text(
                    content,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Nút xem bản gốc (Tùy chọn)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // TODO: Mở URL gốc của bài báo
                      },
                      icon: const Icon(Icons.link, color: Colors.blue),
                      label: const Text(
                        'Đọc bài viết gốc',
                        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}