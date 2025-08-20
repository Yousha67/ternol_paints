import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class DeleteCategoryListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Delete Categories',style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
        backgroundColor: AppTheme.darkBlue,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width:  MediaQuery.of(context).size.width,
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
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('categories').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            var categories = snapshot.data!.docs;

            return GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.7,  // Adjust this for card height-to-width ratio
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                var category = categories[index].data() as Map<String, dynamic>;

                // Extracting the category fields safely
                String name = category['name'] ?? 'Unnamed Category';
                String brand = category['brand'] ?? 'Unknown Brand';
                String type = category['type'] ?? 'Unknown Type';
                String imageUrl = category['imageUrl'] ?? '';  // If no imageUrl, it'll be an empty string

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  color: AppTheme.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Display the category image or a placeholder icon with fixed height
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          child:CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover,   placeholder: (context, url) => const CircularProgressIndicator(),
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),)

                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.deepPurpleAccent,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,  // Handle long text gracefully
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Brand: $brand',
                              style: TextStyle(fontSize: 14, color: Colors.black87),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Type: ${type.toUpperCase()}',
                              style: TextStyle(fontSize: 14, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.delete, color: Colors.white),
                            label: Text('Delete', style: TextStyle(color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,  // Background color
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              deleteCategory(context,categories[index].id);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Function to delete a category
  void deleteCategory(BuildContext context,String categoryId) {
    FirebaseFirestore.instance.collection('categories').doc(categoryId).delete().then((value) {
      // Optionally show a success message or update the UI
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: AppTheme.white,
          content: Text(
            "Category deleted successfully",
            style: TextStyle(fontSize: 18.0),
          ),duration: Duration(seconds: 1)
      ));
    }).catchError((error) {
      // Optionally show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete category: $error')),
      );

    });
  }
}
