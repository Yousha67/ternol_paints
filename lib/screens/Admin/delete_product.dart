import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class ProductListScreen extends StatefulWidget {
  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // State variable for the search query
  String searchQuery = '';

  // Function to filter products based on the search query
  List<QueryDocumentSnapshot> _filterProducts(List<QueryDocumentSnapshot> products) {
    if (searchQuery.isEmpty) {
      return products; // Return all products if search query is empty
    }
    return products.where((product) {
      var productData = product.data() as Map<String, dynamic>;
      // Check if the product title matches the search query (case insensitive)
      return productData['title'].toString().toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Delete Product', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.darkBlue,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFccccff),
              Color(0xFFD3D3D3),
            ],
          ),
        ),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value; // Update the search query
                  });
                },
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Search Product',
                  labelStyle: TextStyle(color: Colors.teal),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                  fillColor: Colors.white,
                  filled: true,
                  prefixIcon: Icon(Icons.search, color: Colors.teal),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  var products = snapshot.data!.docs;
                  final filteredProducts = _filterProducts(products); // Filter products based on search query

                  return GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1, // One product per row for a cleaner look
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      var productData = filteredProducts[index].data() as Map<String, dynamic>;

                      // Extract product details
                      String name = productData['title'] ?? 'Unnamed Product';
                      String brand = productData['brand'] ?? 'Unknown Brand';
                      String category = productData['category'] ?? 'Unknown Category';
                      String imageUrl = productData['imageUrl'] ?? '';
                      List sizes = productData['sizes'] ?? [];

                      // Format sizes and prices for display
                      String sizesAndPrices = sizes
                          .map((sizePrice) => '${sizePrice['size']} - PKR:${sizePrice['price']}')
                          .join('\n'); // Combines sizes and prices in a readable format

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        color: AppTheme.white,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child:CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover, height: 150, width: 150,   placeholder: (context, url) => const CircularProgressIndicator(),
                                    errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),)

                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: Colors.deepPurpleAccent,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 6),
                                        Text('Brand: $brand', style: TextStyle(fontSize: 14, color: Colors.black87)),
                                        Text('Category: $category', style: TextStyle(fontSize: 14, color: Colors.black87)),
                                        SizedBox(height: 6),
                                        Text(
                                          'Sizes & Prices:\n$sizesAndPrices', // Display sizes and prices
                                          style: TextStyle(fontSize: 14, color: Colors.black87),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: ElevatedButton.icon(
                                    icon: Icon(Icons.delete, color: Colors.white),
                                    label: Text('Delete', style: TextStyle(color: Colors.white)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    // Deletes product when pressed
                                    onPressed: () {
                                      deleteProduct(context, filteredProducts[index].id);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Delete product from Firestore with feedback message
  void deleteProduct(BuildContext context, String productId) {
    FirebaseFirestore.instance.collection('products').doc(productId).delete().then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product deleted successfully'),duration: Duration(seconds: 1)),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete product: $error'),duration: Duration(seconds: 1),),
      );
    });
  }
}
