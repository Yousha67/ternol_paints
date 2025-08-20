import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../themes/app_theme.dart';
import 'update_product.dart'; // Include the updated UpdateProductScreen

class ProductListScreenUpdate extends StatefulWidget {
  @override
  _ProductListScreenUpdateState createState() =>
      _ProductListScreenUpdateState();
}

class _ProductListScreenUpdateState extends State<ProductListScreenUpdate> {
  // State variable for the search query
  String searchQuery = '';

  // Function to filter products based on the search query
  List<QueryDocumentSnapshot> _filterProducts(List<QueryDocumentSnapshot> products) {
    if (searchQuery.isEmpty) {
      return products; // Return all products if search query is empty
    }
    return products.where((product) {
      var productData = product.data() as Map<String, dynamic>;
      // Check if the product name matches the search query (case insensitive)
      return productData['title']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Product List",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.darkBlue,
        centerTitle: true,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 1.5,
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
                  labelStyle: TextStyle(
                      color: Colors.teal, fontWeight: FontWeight.bold),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                  fillColor: Colors.white,
                  filled: true,
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.teal,
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('products').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  final products = snapshot.data!.docs;
                  final filteredProducts = _filterProducts(products); // Filter products based on search query

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Two cards per row
                        crossAxisSpacing: 8.0,
                        mainAxisSpacing: 8.0,
                        childAspectRatio: 3 / 4, // Adjust card aspect ratio
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        var product = filteredProducts[index];
                        var productData = product.data() as Map<String, dynamic>;

                        // Safely access fields and provide default values if they don't exist
                        String name = productData['title'] ?? 'Unnamed Product';
                        String brand = productData['brand'] ?? 'Unknown Brand';
                        String category = productData['category'] ?? 'Unknown Category'; // New field
                        String imageUrl = productData['imageUrl'] ?? ''; // Use imagePath for the image URL
                        List sizes = productData['sizes'] ?? []; // Sizes array

                        // Prepare sizes and prices text
                        String sizesAndPrices = sizes
                            .map((sizePrice) =>
                        '${sizePrice['size']} - PKR:${sizePrice['price']}')
                            .join('\n'); // Combine all sizes and prices in a readable format

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdateProductScreen(
                                  productId: product.id, // Pass product ID
                                  name: name, // Pass product name
                                  brand: brand, // Pass product brand
                                  category: category, // Pass product category
                                  imageUrl: imageUrl, // Pass product image
                                  sizes: sizes, // Pass product sizes and prices
                                ),
                              ),
                            );
                          },
                          child: Card(
                            color: AppTheme.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            elevation: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12)),
                                    child: CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const CircularProgressIndicator(),
                                      errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                Padding(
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
                                      SizedBox(height: 4),
                                      Text(
                                        'Brand: $brand',
                                        style: TextStyle(
                                            color: Colors.grey[700], fontSize: 12),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Category: $category',
                                        style: TextStyle(
                                            color: Colors.grey[700], fontSize: 12),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Sizes & Prices:\n$sizesAndPrices', // Display sizes and prices
                                        style: TextStyle(
                                            color: Colors.grey[700], fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
