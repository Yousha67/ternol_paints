import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/screens/Admin/add_brand.dart';
import 'package:ternol_paints/screens/Admin/update_brand.dart';
import 'package:ternol_paints/themes/app_theme.dart'; // Import your app theme

class ManageBrandsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Brands',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.darkBlue, // Use dark blue from your app theme
      ),
      body: Container(
        height: MediaQuery
            .of(context)
            .size
            .height,
        width: MediaQuery.of(context).size.width,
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
          stream: FirebaseFirestore.instance.collection('brands').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No brands available.', style: TextStyle(color: Colors.black54)));
            }

            final brands = snapshot.data!.docs;

            return ListView.builder(
              itemCount: brands.length,
              itemBuilder: (context, index) {
                final brand = brands[index];
                final image= brand['imageUrl']??'';
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16), // Card margins
                  elevation: 4, // Card shadow
                  color: Colors.blueGrey,
                  child: ListTile(
                    title: Text(
                      brand['name'],
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    leading:
                        ClipOval(
                      child: CachedNetworkImage(
                       imageUrl:  image,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const CircularProgressIndicator(),
                        errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 40, color: Colors.grey),
                      ),
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: AppTheme.white), // Edit icon color
                          onPressed: () {
                            // Navigate to the update screen with the brand ID
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdateBrandScreen(brandId: brand.id),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red), // Delete icon color
                          onPressed: () async {
                            // Delete the brand
                            await FirebaseFirestore.instance.collection('brands').doc(brand.id).delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Brand deleted successfully'),duration: Duration(seconds: 1)),
                            );
                          },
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to AddBrandScreen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddBrandScreen()),
          );
        },
        child: Icon(Icons.add,color: Colors.black,),
        backgroundColor: Colors.greenAccent, // Floating button color
      ),
    );
  }
}
