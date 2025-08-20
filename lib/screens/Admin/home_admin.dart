import 'package:flutter/material.dart';
import 'package:ternol_paints/screens/Admin/banner.dart';
import 'package:ternol_paints/screens/Admin/categories_list.dart';
import 'package:ternol_paints/screens/Admin/delete_category.dart';
import 'package:ternol_paints/screens/Admin/manage_brands.dart';
import 'package:ternol_paints/screens/Admin/product_list.dart';
import '../../themes/app_theme.dart';
import 'add_product.dart';
import 'delete_product.dart';
import 'add_brand.dart'; // Page to add brands
import 'add_category.dart'; // Page to add categories

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Panel',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.darkBlue,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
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
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 10.0,),
              const Text(
                'Manage the System',
                style: TextStyle(
                  fontSize: 30.0,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBlue,
                ),
                textAlign: TextAlign.center,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("Banner",style: TextStyle(color: AppTheme.darkBlue,fontSize: 23,fontWeight: FontWeight.bold),),
                    SizedBox(height: 15.0,),
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => BannerAdminPage()), // AddBrandScreen for adding paint brands
                        );
                      },
                      text: 'Manage Banner',
                      icon: Icons.add_circle,
                      gradientColors: [Colors.purpleAccent, Colors.purple],
                    ),
                    const SizedBox(height: 20.0),

                    Text("Brands",style: TextStyle(color: AppTheme.darkBlue,fontSize: 23,fontWeight: FontWeight.bold),),
                    SizedBox(height: 15.0,),

                    // Button for Adding Paint Brand
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddBrandScreen()), // AddBrandScreen for adding paint brands
                        );
                      },
                      text: 'Add  Brand',
                      icon: Icons.add_circle,
                      gradientColors: [Colors.purpleAccent, Colors.purple],
                    ),
                    const SizedBox(height: 20.0),
                    //Manage Brand
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ManageBrandsScreen()),
                        );
                      },
                      text: 'Manage Brand',
                      icon: Icons.manage_accounts_outlined,
                      gradientColors: [Colors.teal, Colors.blue],
                    ),

                    const SizedBox(height: 20.0),

                    Text("Categories",style: TextStyle(color: AppTheme.darkBlue,fontSize: 23,fontWeight: FontWeight.bold),),
                    SizedBox(height: 15.0,),

                    // Button for Adding Paint Category
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddCategoryScreen(type: 'paint')), // Adding paint category
                        );
                      },
                      text: 'Add Paint Category',
                      icon: Icons.add_circle,
                      gradientColors: [Colors.purpleAccent, Colors.purple],
                    ),
                    const SizedBox(height: 20.0),
                    // Button for Adding Hardware Category
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddCategoryScreen(type: 'hardware')), // Adding hardware category
                        );
                      },
                      text: 'Add Hardware Category',
                      icon: Icons.add_circle,
                      gradientColors: [Colors.purpleAccent, Colors.purple],
                    ),

                    const SizedBox(height: 20.0),
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => CategoriesListListScreenUpdate()),
                        );
                      },
                      text: 'Update Category',
                      icon: Icons.update,
                      gradientColors: [Colors.teal, Colors.blue],
                    ),
                    const SizedBox(height: 20.0),

                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => DeleteCategoryListScreen()),
                        );
                      },
                      text: 'Delete Category',
                      icon: Icons.delete,
                      gradientColors: [Colors.redAccent, Colors.red],
                    ),
                    const SizedBox(height: 20.0),


                    Text("Products",style: TextStyle(color: AppTheme.darkBlue,fontSize: 23,fontWeight: FontWeight.bold),),
                    SizedBox(height: 15.0,),

                    // Button for Adding Product
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddProductScreen()),
                        );
                      },
                      text: 'Add Product',
                      icon: Icons.add_circle,
                      gradientColors: [Colors.purpleAccent, Colors.purple],
                    ),
                    const SizedBox(height: 20.0),

                    // Button for Updating Product
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ProductListScreenUpdate()),
                        );
                      },
                      text: 'Update Product',
                      icon: Icons.update,
                      gradientColors: [Colors.teal, Colors.blue],
                    ),

                    const SizedBox(height: 20.0),

                    // Button for Deleting Product
                    _buildAdminButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ProductListScreen()),
                        );
                      },
                      text: 'Delete Product',
                      icon: Icons.delete,
                      gradientColors: [Colors.redAccent, Colors.red],
                    ),

                    const SizedBox(height: 20.0),




                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom reusable button widget with gradients
  Widget _buildAdminButton({
    required VoidCallback onPressed,
    required String text,
    required IconData icon,
    required List<Color> gradientColors,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradientColors),
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(icon, size: 30.0, color: Colors.white),
            const SizedBox(width: 20.0),
            Text(
              text,
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
