import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/model/paint_details.dart'; // Ensure this page handles both Paint and Hardware
import 'package:ternol_paints/model/paint_images.dart';
import '../components/app_scaffold.dart';
import '../themes/app_theme.dart';
import '../themes/package_theme.dart';

class HardwareCategoryScreen extends StatefulWidget {
  final String title; // Title of the category

  const HardwareCategoryScreen({
    Key? key,
    required this.title, // Require the title
  }) : super(key: key);

  @override
  State<HardwareCategoryScreen> createState() => _HardwareCategoryScreenState();
}

class _HardwareCategoryScreenState extends State<HardwareCategoryScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return AppScaffold(
      appbar: AppBar(
        title: Text(
          widget.title, // Use the title passed to the screen
          style:  TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: isDarkMode? Colors.white:Colors.black,
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Container(
       color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('category', isEqualTo: widget.title)
                  .where('type', isEqualTo: 'Hardware')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading products'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No products found'));
                }

                final productList = snapshot.data!.docs;

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: productList.length,
                  itemBuilder: (context, index) {
                    final productData = productList[index].data() as Map<String, dynamic>;
                    final productName = productData['title'] ?? 'No Name';
                    final productImageUrl = productData['imageUrl'] ?? 'https://via.placeholder.com/150';
                    final productBrand = productData['brand'] ?? 'No brand available';
                    final productType = productData['type'] ?? 'No type available';
                    final category =productData['category'] ?? 'Uncategorized'; // ✅ Fix category
                    final suitableFor= List<String>.from(productData['suitable_for'] ?? []); // ✅ Fix suitable_for
                    final features= List<String>.from(productData['features'] ?? []);// ✅ Fix features
                    final sizesAndPrices = List<Map<String, dynamic>>.from(
                      productData['sizes'] ?? [{'size': 'N/A', 'price': 0.0}],
                    );

                    return GestureDetector(
                      onTap: () {
                        // Navigate to the hardware detail screen, passing the selected product
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => PaintDetailsPage( // Ensure this page is compatible with both Paint and Hardware
                              selectedPaintBox: PaintBox(
                                title: productName,
                                imagePath: productImageUrl,
                                brand: productBrand,
                                type: productType,
                                category: category,
                                suitableFor: suitableFor,
                                features: features,
                                sizesAndPrices: sizesAndPrices,
                              ),
                            ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              const begin = Offset(1.0, 0.0);
                              const end = Offset.zero;
                              const curve = Curves.easeInOut;

                              var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                              var offsetAnimation = animation.drive(tween);

                              return SlideTransition(position: offsetAnimation, child: child);
                            },
                          ),
                        );
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        elevation: 5,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20.0),
                            color: isDarkMode?AppTheme1.grey:AppTheme1.darkBlue,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(12),
                                    topLeft: Radius.circular(12),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: productImageUrl, // Use placeholder if URL is null
                                    height: 150,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const CircularProgressIndicator(),
                                    errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                                  )
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  productName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:  TextStyle(
                                    color: isDarkMode?AppTheme1.white:Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Wrap(
                                spacing: 8.0,
                                runSpacing: 4.0,
                                children: [
                                  // Show the size and price with the lowest price if the list is not empty
                                  if (sizesAndPrices.isNotEmpty)
                                    Text(
                                      '${sizesAndPrices.reduce((a, b) => a['price'] < b['price'] ? a : b)['size']}: PKR ${sizesAndPrices.reduce((a, b) => a['price'] < b['price'] ? a : b)['price']}',
                                      style:  TextStyle(
                                        fontSize: 12,
                                        color: isDarkMode?AppTheme1.white:Colors.white,
                                      ),
                                    ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
