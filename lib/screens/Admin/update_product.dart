import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart'; // For image picking
import '../../themes/app_theme.dart'; // Use the provided theme for color scheme

class UpdateProductScreen extends StatefulWidget {
  final String productId; // Product ID
  final String name; // Product name
  final String brand; // Product brand
  final String category; // Product category
  final String imageUrl; // Product image URL
  final List sizes; // List of sizes and prices as Map

  // Constructor
  UpdateProductScreen({
    required this.productId,
    required this.name,
    required this.brand,
    required this.category,
    required this.imageUrl,
    required this.sizes,
  });

  @override
  _UpdateProductScreenState createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController sizeController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  String selectedImageUrl = '';  // Variable for new image URL (or default to existing)
  List<TextEditingController> sizeControllers = [];
  List<TextEditingController> priceControllers = [];

  @override
  void initState() {
    super.initState();
    nameController.text = widget.name;
    brandController.text = widget.brand;
    categoryController.text = widget.category;
    selectedImageUrl = widget.imageUrl; // Set initial image URL

    // Initialize size and price controllers based on passed sizes
    widget.sizes.forEach((sizePrice) {
      sizeControllers.add(TextEditingController(text: sizePrice['size']));
      priceControllers.add(TextEditingController(text: sizePrice['price'].toString()));
    });
  }

  @override
  void dispose() {
    // Dispose the controllers to prevent memory leaks
    nameController.dispose();
    brandController.dispose();
    categoryController.dispose();
    sizeControllers.forEach((controller) => controller.dispose());
    priceControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Update Product'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image update section

              SizedBox(height: 20),

              // Name field
              _buildTextField(nameController, 'Product Name'),
              SizedBox(height: 16),

              // Brand field
              _buildTextField(brandController, 'Brand'),
              SizedBox(height: 16),

              // Category field
              _buildTextField(categoryController, 'Category'),
              SizedBox(height: 16),

              // Sizes and Prices Section
              Text("Sizes and Prices", style: _sectionHeaderStyle()),
              SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                itemCount: sizeControllers.length,
                itemBuilder: (context, index) {
                  return _buildSizePriceRow(index);
                },
              ),
              SizedBox(height: 20),

              // Add another size/price
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      sizeControllers.add(TextEditingController());
                      priceControllers.add(TextEditingController());
                    });
                  },
                  child: Text("Add Size/Price"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkBlue,
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Save button
              Center(
                child: ElevatedButton(
                  onPressed: updateProduct,
                  child: Text("Save Changes", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkBlue,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Function to build TextField with consistent styling
  Widget _buildTextField(TextEditingController controller, String labelText) {
    return TextField(
      controller: controller,
      style: TextStyle(color: AppTheme.blackLight),
      decoration: InputDecoration(
        fillColor: AppTheme.white,
        labelText: labelText,
        labelStyle: TextStyle(color: AppTheme.darkBlue),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  // Function to build size and price row
  Widget _buildSizePriceRow(int index) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(

        children: [
          // Size TextField
          Expanded(
            child: _buildTextField(sizeControllers[index], 'Size'),
          ),
          SizedBox(width: 10),
          // Price TextField
          Expanded(
            child: _buildTextField(priceControllers[index], 'Price'),
          ),
          SizedBox(width: 10),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              setState(() {
                sizeControllers.removeAt(index);
                priceControllers.removeAt(index);
              });
            },
          ),
        ],
      ),
    );
  }

  // Section header style
  TextStyle _sectionHeaderStyle() {
    return TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 18,
      color: AppTheme.darkBlue,
    );
  }

  // Update product function to save changes
  void updateProduct() {
    List<Map<String, dynamic>> updatedSizes = [];
    for (int i = 0; i < sizeControllers.length; i++) {
      updatedSizes.add({
        'size': sizeControllers[i].text,
        'price': double.tryParse(priceControllers[i].text) ?? 0.0,
      });
    }

    // Update the product details in Firestore
    FirebaseFirestore.instance.collection('products').doc(widget.productId).update({
      'title': nameController.text,
      'brand': brandController.text,
      'category': categoryController.text,
     // 'imageUrl': selectedImageUrl, // Updated image URL
      'sizes': updatedSizes, // Updated sizes and prices
    }).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product updated successfully'),duration: Duration(seconds: 1)),
      );
      Navigator.pop(context);
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update product: $error'),duration: Duration(seconds: 1)),
      );
    });
  }
}
