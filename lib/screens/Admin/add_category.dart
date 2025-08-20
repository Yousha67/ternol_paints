import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class AddCategoryScreen extends StatefulWidget {
  final String type;

  const AddCategoryScreen({Key? key, required this.type}) : super(key: key);

  @override
  _AddCategoryScreenState createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController brandController = TextEditingController(); // For brand name
  File? _image; // Variable to hold the selected image file
  final ImagePicker _picker = ImagePicker();
  String? selectedBrand; // To store the selected brand name
  List<String> brandList = []; // List to store brands fetched from Firestore

  @override
  void initState() {
    super.initState();
    _fetchBrands();
  }

  // Fetch available brands from Firestore
  Future<void> _fetchBrands() async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('brands') // Assuming you have a 'brands' collection in Firestore
          .get();

      setState(() {
        brandList = querySnapshot.docs
            .map((doc) => doc['name'] as String)
            .toList(); // Get brand names from Firestore
      });
    } catch (e) {
      print('Error fetching brands: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${widget.type} Category', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: AppTheme.darkBlue, // AppBar color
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
              // TextField for category name
              TextField(
                controller: categoryController,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  labelStyle: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                  fillColor: Colors.white,
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),

              // Dropdown for brand name
              brandList.isEmpty
                  ? CircularProgressIndicator() // Show loading indicator while fetching brands
                  : DropdownButtonFormField<String>(
                value: selectedBrand,
                onChanged: (newValue) {
                  setState(() {
                    selectedBrand = newValue;
                    brandController.text = newValue ?? ''; // Update brand text field
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Brand Name',
                  labelStyle: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(0),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  fillColor: Colors.white,
                  filled: true,
                ),
                dropdownColor: AppTheme.white,
                items: brandList.map((brand) {
                  return DropdownMenuItem<String>(
                    value: brand,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(brand,textAlign: TextAlign.center,),
                          const Divider(color: Colors.grey,),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                hint: Text('Select a brand',style: TextStyle(color: AppTheme.blackLight),),

                icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 16),

              // Display selected image in a styled container or show camera icon if no image is selected
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(
                      color: _image == null ? Colors.grey[300] : null, // Light grey if no image
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal, width: 2), // Border color
                    ),
                    child: _image == null
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 40, color: Colors.teal), // Camera icon
                          const SizedBox(height: 8),
                          Text('Tap to pick an image', style: TextStyle(color: Colors.teal)), // Instruction text
                        ],
                      ),
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Button to add category
              Center(
                child: ElevatedButton(
                  onPressed: _addCategory,
                  child: Text('Add Category', style: TextStyle(color: Colors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent, // Button color
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Function to pick an image from the gallery
  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path); // Save the selected image
      });
    }
  }

  // Function to upload the image to Firebase Storage
  Future<String> uploadImageToFirebase(File image) async {
    try {
      FirebaseStorage storage = FirebaseStorage.instanceFor(
        bucket: 'ternolpaints.appspot.com',  // Replace with the correct bucket
      );
      // Create a unique file name
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();

      // Reference to Firebase Storage
      Reference ref = storage.ref().child('categories/$fileName');

      // Upload the image
      await ref.putFile(image);

      // Get the download URL
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl; // Return the download URL
    } catch (e) {
      print('Error uploading image: $e');
      return ''; // Return an empty string in case of error
    }
  }

  // Function to add category to Firestore
  void _addCategory() async {
    if (categoryController.text.isEmpty || selectedBrand == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both category and brand names'),duration: Duration(seconds: 1)),
      );
      return;
    }

    // Check for duplicate category under the same brand
    bool exists = await _checkIfCategoryExists(
      categoryController.text.trim(),
      selectedBrand!,
    );

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category "${categoryController.text}" already exists for brand "$selectedBrand"'),duration: Duration(seconds: 1)),
      );
      return; // Stop execution if the category already exists under the same brand
    }

    String imageUrl = '';

    // Upload the image to Firebase Storage and get the URL
    if (_image != null) {
      imageUrl = await uploadImageToFirebase(_image!);
    }

    // Add category details to Firestore
    FirebaseFirestore.instance.collection('categories').add({
      'name': categoryController.text,
      'brand': selectedBrand, // Use the selected brand
      'type': widget.type, // 'paint' or 'hardware'
      'imageUrl': imageUrl, // Image URL from Firebase Storage
    }).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category added successfully'),duration: Duration(seconds: 1)),
      );
      Navigator.pop(context);
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add category: $error'),duration: Duration(seconds: 1)),
      );
    });
  }

  // Function to check if the category already exists under the same brand
  Future<bool> _checkIfCategoryExists(String categoryName, String brandName) async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('categories')
        .where('name', isEqualTo: categoryName)
        .where('brand', isEqualTo: brandName) // Check for the same brand
        .get();

    return querySnapshot.docs.isNotEmpty; // Return true if there's at least one document
  }

}
/*
// Function to check if the category already exists under the same brand
  Future<bool> _checkIfCategoryExists(String categoryName, String brandName) async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('categories')
        .where('name', isEqualTo: categoryName)
        .where('brand', isEqualTo: brandName) // Check for the same brand
        .get();

    return querySnapshot.docs.isNotEmpty; // Return true if there's at least one document
  }

}*/
