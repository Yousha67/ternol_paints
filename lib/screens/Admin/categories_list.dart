import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/screens/Admin/update_category.dart';
import '../../themes/app_theme.dart';
import 'update_product.dart';  // Include the updated UpdateProductScreen

class CategoriesListListScreenUpdate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Category List",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),),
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
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('categories').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final categories = snapshot.data!.docs;

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,  // Two cards per row
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                  childAspectRatio: 0.7 // Adjust card aspect ratio
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  var category = categories[index];
                  var categoryData = category.data() as Map<String, dynamic>;

                  // Safely access fields and provide default values if they don't exist
                  String name = categoryData.containsKey('name') ? categoryData['name'] : 'Unnamed Category';
                  String brand = categoryData.containsKey('brand') ? categoryData['brand'] : 'Unknown Brand';
                  String type = categoryData.containsKey('type') ? categoryData['type'] : 'Unknown Type';
                  String imageUrl = categoryData.containsKey('imageUrl') && categoryData['imageUrl'] != null
                      ? categoryData['imageUrl']
                      : '';

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UpdateCategoryScreen(
                            categoryId: category.id,
                            categoryData: categoryData,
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
                           ClipRRect(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              height: 150,
                              width: 150,
                              placeholder: (context, url) => const CircularProgressIndicator(),
                              errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),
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
                                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Type: $type',
                                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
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
    );
  }
}
