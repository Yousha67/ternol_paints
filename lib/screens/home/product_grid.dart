/*// ... other imports ...
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../model/paint_details.dart';
import '../../model/paint_images.dart';
import 'home_page.dart';

class ProductGrid extends StatefulWidget {
  final ProductFilter selectedFilter;

  const ProductGrid({Key? key, required this.selectedFilter}) : super(key: key);

  @override
  State<ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends State<ProductGrid> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error loading products'));
          }

          final products = snapshot.data!.docs;
          final filteredProducts = products.where((product) {
            final productData = product.data() as Map<String, dynamic>;
            if (_selectedFilter == ProductFilter.all) {
              return true; // Include all products
            } else if (_selectedFilter == ProductFilter.paints) {
              return productData['type'] == 'Paint';
            } else {
              return productData['type'] == 'Hardware';
            }
          }).toList();

          return GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: filteredProducts.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10.0,
              crossAxisSpacing: 10.0,
              childAspectRatio: 0.6,
            ),
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              final productData = product.data() as Map<String, dynamic>;

              final imageUrl = productData['imageUrl'] ?? '';
              final title = productData['title'] ?? 'No Title';
              final price = productData['price'] ?? 'No Price';
              final brand = productData['brand'] ?? 'No Brand';
              final type = productData['type'] ?? 'No type';
              final size = productData['size'] ?? 'No Size';

              return Card(
                elevation: 8.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                color: Colors.white,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaintDetailsPage(
                          selectedPaintBox: PaintBox(
                            title: title,
                            imagePath: imageUrl,
                            price: price,
                            size: size,
                            type: type,
                            brand: brand,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(16.0),
                              topRight: Radius.circular(16.0)
                          ),
                          child: Image.network(imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover)),
                      SizedBox(height: 8.0),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            Text(
                              'PKR: $price',
                              style: TextStyle(
                                // fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'Brand: $brand',
                              style: TextStyle(
                                // fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ],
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
    );
  }
}
*/