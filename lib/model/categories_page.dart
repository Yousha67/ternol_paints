import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ternol_paints/model/paint_category_screen.dart';
import 'package:ternol_paints/themes/app_theme.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class CategoriesPage extends StatelessWidget {
  final String brandName;

  CategoriesPage({required this.brandName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '$brandName Categories',
          style:  TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color:isDarkMode? Colors.white:Colors.black, // White text for AppBar
          ),
        ),
        backgroundColor: theme.scaffoldBackgroundColor, // Dark blue AppBar color
        elevation: 0,
      ),
      body: Container(
        color: theme.scaffoldBackgroundColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('categories')
                  .where('brand', isEqualTo: brandName) // Filter categories by brand name
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading categories'));
                }

                final categoryDocs = snapshot.data!.docs;

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // Two items per row
                    crossAxisSpacing: 16.0, // Space between cards horizontally
                    mainAxisSpacing: 16.0, // Space between cards vertically
                  ),
                  itemCount: categoryDocs.length,
                  itemBuilder: (context, index) {
                    final categoryData = categoryDocs[index].data() as Map<String, dynamic>;
                    final name = categoryData['name'] ?? 'No Name';
                    final imageUrl = categoryData['imageUrl'] ?? '';
                    final priceString = categoryData['price'] ?? '0';
                    final price = double.tryParse(priceString) ?? 0.0; // Convert to double
                    final size = categoryData['size'] ?? 'No Size';
                    final brand = categoryData['brand'] ?? 'No Brand';
                    final type = categoryData['type'] ?? 'No Type';

                    return GestureDetector(
                      onTap: () {
                        // Navigate to a new page with the selected category data
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => PaintCategoryScreen(
                              title: name,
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
                          borderRadius: BorderRadius.circular(20.0), // More rounded corners
                        ),
                        elevation: 8,
                        color: isDarkMode?AppTheme1.grey:AppTheme1.darkBlue,
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl, // Placeholder for category image
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 160.0,
                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                name,
                                style:  TextStyle(
                                  color: isDarkMode?AppTheme1.white:Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      offset: Offset(1.0, 1.0),
                                      blurRadius: 3.0,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (price > 0.0)
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  'PKR $price',
                                  style:  TextStyle(
                                    color: isDarkMode?AppTheme1.white:Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black45,
                                        offset: Offset(1.0, 1.0),
                                        blurRadius: 3.0,
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                          ],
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
