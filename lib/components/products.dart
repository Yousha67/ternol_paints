import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ternol_paints/model/paint_details.dart';
import 'package:ternol_paints/model/paint_images.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class Products extends StatefulWidget {
  final String selectedFilter;
  const Products({super.key, required this.selectedFilter});

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Error loading products'));
            }

            final products = snapshot.data!.docs;
            final filteredProducts = products.where((product) {
              final productData = product.data() as Map<String, dynamic>;
              if (widget.selectedFilter == "All") {
                return true;
              } else if (widget.selectedFilter == "Paint") {
                return productData['type'] == 'Paint';
              } else {
                return productData['type'] == 'Hardware';
              }
            }).toList();

            return AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: snapshot.hasData ? 1.0 : 0.0, // Fade in content once data is loaded
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  final productData = product.data() as Map<String, dynamic>;

                  final imageUrl = productData['imageUrl'] ?? '';
                  final title = productData['title'] ?? 'No Title';
                  final brand = productData['brand'] ?? 'No Brand';
                  final type = productData['type'] ?? 'No Type';
                  final category =productData['category'] ?? 'Uncategorized'; // ✅ Fix category
                  final suitableFor= List<String>.from(productData['suitable_for'] ?? []); // ✅ Fix suitable_for
                  final features= List<String>.from(productData['features'] ?? []);// ✅ Fix features
                  final sizesAndPrices = List<Map<String, dynamic>>.from(
                    productData['sizes'] ?? [{'size': 'N/A', 'price': 0.0}],
                  );

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    decoration: BoxDecoration(
                      color: isDarkMode?AppTheme1.grey:AppTheme1.white,
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10.0,
                          spreadRadius: 3.0,
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) {
                              return PaintDetailsPage(
                                selectedPaintBox: PaintBox(
                                  title: title,
                                  imagePath: imageUrl,
                                  brand: brand,
                                  type: type,
                                  category: category,
                                  suitableFor: suitableFor,
                                  features: features,
                                  sizesAndPrices: sizesAndPrices,

                                ),
                              );
                            },
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              const begin = Offset(1.0, 0.0);  // Slide from right to left
                              const end = Offset.zero;
                              const curve = Curves.easeInOut;

                              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                              var offsetAnimation = animation.drive(tween);

                              return SlideTransition(position: offsetAnimation, child: child);
                            },
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: CachedNetworkImage(
                                imageUrl: imageUrl,
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.white,
                                  ),
                                ),
                                errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                              ),
                            ),
                            const SizedBox(width: 16.0),
                            // Product Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                  const SizedBox(height: 8.0),
                                  Text(
                                    'Brand: $brand',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDarkMode?AppTheme1.white:Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  if (sizesAndPrices.isNotEmpty)
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.local_offer,
                                          color: Colors.greenAccent,
                                          size: 16.0,
                                        ),
                                        const SizedBox(width: 6.0),
                                        Text(
                                          '${sizesAndPrices.reduce((a, b) => a['price'] < b['price'] ? a : b)['size']}: PKR ${sizesAndPrices.reduce((a, b) => a['price'] < b['price'] ? a : b)['price']}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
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
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
