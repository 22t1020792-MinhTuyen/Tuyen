import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Bai5SanPhamAPI extends StatefulWidget {
  const Bai5SanPhamAPI({super.key});

  @override
  State<Bai5SanPhamAPI> createState() => _Bai5SanPhamAPIState();
}

class _Bai5SanPhamAPIState extends State<Bai5SanPhamAPI> {
  List products = [];
  bool loading = true;
  String selectedCategory = 'Tất cả'; // Thêm state cho bộ lọc danh mục
  List<String> categories = ['Tất cả']; // Danh sách danh mục

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // Hàm lấy dữ liệu và danh mục
  Future<void> fetchProducts() async {
    final url = Uri.parse('https://fakestoreapi.com/products');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final fetchedProducts = json.decode(response.body);
      
      // Lấy danh sách danh mục duy nhất
      Set<String> categorySet = {'Tất cả'};
      for (var product in fetchedProducts) {
        if (product['category'] != null) {
          categorySet.add(product['category'].toString());
        }
      }

      setState(() {
        products = fetchedProducts;
        categories = categorySet.toList();
        loading = false;
      });
    } else {
      // Xử lý lỗi
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lỗi khi tải dữ liệu sản phẩm.')),
        );
      }
      setState(() => loading = false);
    }
  }

  // Lọc sản phẩm theo danh mục
  List get filteredProducts {
    if (selectedCategory == 'Tất cả') {
      return products;
    }
    return products.where((p) => p['category'] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Cửa Hàng Yêu Thích',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {
              // Thêm chức năng tìm kiếm
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black87),
            onPressed: () {
              // Đến giỏ hàng
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🏷 CATEGORY CHIPS (Bộ lọc danh mục)
          if (categories.length > 1 && !loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = category == selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(
                          category.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black54,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: isSelected
                            ? Colors.deepOrange.shade400
                            : Colors.grey.shade200,
                        onPressed: () {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide.none,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          /// 📦 PRODUCT LIST
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filteredProducts.isEmpty
                    ? Center(
                        child: Text(
                          'Không có sản phẩm nào trong danh mục ${selectedCategory.toUpperCase()}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 15,
                          crossAxisSpacing: 15,
                          childAspectRatio: 0.65, // Giữ nguyên tỉ lệ để phù hợp
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return ProductCard(product: product);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 🛍 PRODUCT CARD - Thiết kế lại
//////////////////////////////////////////////////////////////////////////////
class ProductCard extends StatelessWidget {
  final dynamic product;

  const ProductCard({super.key, required this.product});

  String get _categoryName {
    String? category = product['category'];
    return category != null
        ? category.split(' ').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ')
        : 'Sản phẩm';
  }

  @override
  Widget build(BuildContext context) {
    // Xử lý giá tiền (chỉ lấy 2 chữ số thập phân)
    final price = product['price'].toDouble();
    final formattedPrice = '\$${price.toStringAsFixed(2)}';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGE
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Center(
                  child: Hero( // Thêm Hero animation
                    tag: 'product_image_${product['id']}',
                    child: Image.network(
                      product['image'],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                ),
              ),
            ),

            /// DETAILS
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    /// 🏷 CATEGORY (Thêm nhãn danh mục)
                    Text(
                      _categoryName,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange.shade400,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),

                    /// 📦 NAME
                    Text(
                      product['title'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),

                    /// 💲 PRICE + RATING
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// 💲 PRICE
                        Text(
                          formattedPrice,
                          style: const TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),

                        /// ⭐ RATING
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              product['rating']['rate'].toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////
/// 📄 PRODUCT DETAIL - Thiết kế lại
//////////////////////////////////////////////////////////////////////////////
class ProductDetailPage extends StatelessWidget {
  final dynamic product;

  const ProductDetailPage({super.key, required this.product});

  // Hàm tạo Icon ngôi sao dựa trên điểm rating
  Widget buildRatingStars(double rating) {
    List<Widget> stars = [];
    int fullStars = rating.floor();
    bool hasHalfStar = (rating - fullStars) >= 0.5;

    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(const Icon(Icons.star, color: Colors.amber, size: 20));
      } else if (i == fullStars && hasHalfStar) {
        stars.add(
            const Icon(Icons.star_half, color: Colors.amber, size: 20));
      } else {
        stars.add(
            const Icon(Icons.star_border, color: Colors.amber, size: 20));
      }
    }
    return Row(children: stars);
  }

  @override
  Widget build(BuildContext context) {
    final price = product['price'].toDouble();
    final formattedPrice = '\$${price.toStringAsFixed(2)}';
    final rating = product['rating']['rate'].toDouble();
    final count = product['rating']['count'];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 IMAGE (Hero Animation)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Hero(
                  tag: 'product_image_${product['id']}',
                  child: Image.network(
                    product['image'],
                    height: 300,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 📦 NAME
                  Text(
                    product['title'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// ⭐ RATING & CATEGORY
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          buildRatingStars(rating),
                          const SizedBox(width: 8),
                          Text(
                            '$rating (${count} đánh giá)',
                            style: TextStyle(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Text(
                        product['category'].toString().toUpperCase(),
                        style: TextStyle(
                            color: Colors.deepOrange.shade600,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ],
                  ),

                  const Divider(height: 30, thickness: 1),

                  /// 📄 DESCRIPTION
                  const Text(
                    'Mô tả sản phẩm',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product['description'],
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      
      /// 🛒 BOTTOM BAR (Price and Add to Cart)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Giá:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(
                  formattedPrice,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.deepOrange,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'Đã thêm ${product['title']} vào giỏ hàng!')),
                );
              },
              icon: const Icon(Icons.add_shopping_cart, size: 24),
              label: const Text('Thêm vào giỏ', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}