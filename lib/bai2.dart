import 'package:flutter/material.dart';

class Bai2KhachSan extends StatefulWidget {
  const Bai2KhachSan({super.key});

  @override
  State<Bai2KhachSan> createState() => _Bai2KhachSanState();
}

class _Bai2KhachSanState extends State<Bai2KhachSan> {
  String keyword = '';

  // Dữ liệu khách sạn mẫu
  final List<Map<String, dynamic>> hotels = [
    {
      'name': 'Sunrise Luxury Resort',
      'location': 'Huế, Việt Nam',
      'price': 1250000,
      'rating': 4.7,
      'image': 'assets/images/hotel1.jpg',
      'services': ['Wi-Fi', 'Hồ bơi', 'Ăn sáng'],
    },
    {
      'name': 'Moonlight Boutique Hotel',
      'location': 'Đà Nẵng, Việt Nam',
      'price': 980000,
      'rating': 4.5,
      'image': 'assets/images/hotel2.jpg',
      'services': ['Wi-Fi', 'Spa', 'Gym'],
    },
    {
      'name': 'Coastal View Inn',
      'location': 'Nha Trang, Việt Nam',
      'price': 650000,
      'rating': 4.2,
      'image': 'assets/images/hotel3.jpg',
      'services': ['Wi-Fi', 'Ăn sáng', 'Bãi đỗ xe'],
    },
    {
      'name': 'Hanoi Old Quarter Retreat',
      'location': 'Hà Nội, Việt Nam',
      'price': 720000,
      'rating': 4.8,
      'image': 'assets/images/hotel4.jpg',
      'services': ['Wi-Fi', 'Ăn sáng', 'Phòng họp'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Lọc danh sách khách sạn theo từ khóa
    final filteredHotels = hotels
        .where((h) =>
            h['name'].toLowerCase().contains(keyword.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.indigo.shade50, // Màu nền nhẹ nhàng
      appBar: AppBar(
        title: const Text(
          'Tìm Khách Sạn',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo.shade600, // Thanh AppBar màu xanh đậm
        elevation: 0,
      ),
      body: Column(
        children: [
          /// 🔍 SEARCH BOX (Thiết kế lại)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) {
                setState(() => keyword = value);
              },
              decoration: InputDecoration(
                hintText: 'Nhập tên khách sạn...',
                prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                suffixIcon: keyword.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          setState(() {
                            keyword = '';
                          });
                          // Cần clear text trong TextField nữa,
                          // nhưng ở đây ta chỉ cần thay đổi state là đủ.
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 15.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                      color: Colors.indigo.shade200, width: 1.0),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide:
                      const BorderSide(color: Colors.indigo, width: 2.0),
                ),
              ),
            ),
          ),

          /// 📋 LIST HOTEL
          Expanded(
            child: filteredHotels.isEmpty
                ? Center(
                    child: Text(
                      'Không tìm thấy khách sạn nào cho "$keyword"',
                      style: TextStyle(
                          fontSize: 16, color: Colors.grey.shade600),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredHotels.length,
                    itemBuilder: (context, index) {
                      final hotel = filteredHotels[index];
                      return HotelCard(hotel: hotel);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class HotelCard extends StatelessWidget {
  final Map<String, dynamic> hotel;

  const HotelCard({super.key, required this.hotel});

  // Hàm chuyển đổi giá thành định dạng tiền tệ (ví dụ: 1.250.000 đ)
  String formatPrice(int price) {
    String priceStr = price.toString();
    String formattedPrice = '';
    for (int i = 0; i < priceStr.length; i++) {
      formattedPrice = priceStr[priceStr.length - 1 - i] + formattedPrice;
      if ((i + 1) % 3 == 0 && (i + 1) != priceStr.length) {
        formattedPrice = '.' + formattedPrice;
      }
    }
    return '$formattedPrice đ';
  }

  // Helper để hiển thị Icon cho dịch vụ
  IconData _getServiceIcon(String service) {
    switch (service) {
      case 'Wi-Fi':
        return Icons.wifi;
      case 'Hồ bơi':
        return Icons.pool;
      case 'Ăn sáng':
        return Icons.free_breakfast;
      case 'Spa':
        return Icons.spa;
      case 'Gym':
        return Icons.fitness_center;
      case 'Bãi đỗ xe':
        return Icons.local_parking;
      case 'Phòng họp':
        return Icons.meeting_room;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chuyển đổi services từ List<String> (tôi đã thêm vào dữ liệu mẫu)
    final List<String> services = hotel['services'] as List<String>;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🖼 IMAGE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: hotel['image'] != null
                ? Image.asset(
                    hotel['image'],
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // Xử lý lỗi nếu ảnh không tồn tại
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180,
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Text('Không tải được ảnh'),
                    ),
                  )
                : Container(
                    height: 180,
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🏨 NAME & RATING
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hotel['name'],
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.indigo.shade800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade400,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            hotel['rating'].toString(),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                /// 📍 LOCATION
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.indigo.shade400),
                    const SizedBox(width: 4),
                    Text(
                      hotel['location'],
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    ),
                  ],
                ),

                const Divider(height: 20, thickness: 0.5),

                /// 💰 PRICE & SERVICES
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// 💰 PRICE
                    Text(
                      formatPrice(hotel['price']),
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    /// 🧩 SERVICES (Hiển thị 3 dịch vụ đầu tiên)
                    Row(
                      children: services.take(3).map((service) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Icon(
                            _getServiceIcon(service),
                            size: 20,
                            color: Colors.indigo,
                            semanticLabel: service,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}