import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class AddBrandScreen extends StatefulWidget {
  @override
  _AddBrandScreenState createState() => _AddBrandScreenState();
}

class _AddBrandScreenState extends State<AddBrandScreen> {
  final TextEditingController brandController = TextEditingController();
  File? _image; // Variable to hold the selected image file
  final ImagePicker _picker = ImagePicker();

  String? _selectedType; // To hold the selected type (Paint or Hardware)
  final List<String> _types = ['Paint', 'Hardware']; // Dropdown options

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Brand Name',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
        centerTitle: true,
        backgroundColor: AppTheme.darkBlue, // Changed AppBar color
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TextField for brand name
              TextField(
                controller: brandController,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Brand Name',
                  labelStyle: TextStyle(
                      color: Colors.teal, fontWeight: FontWeight.bold),
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                  fillColor: Colors.white,
                  filled: true,
                ),
              ),
              const SizedBox(height: 16),

              // DropdownButton for selecting type (Paint or Hardware)
              Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: Colors.white, // Change the dropdown list background color to white
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Select Type',
                    labelStyle: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    fillColor: Colors.white,
                    filled: true,

                  ),
                  value: _selectedType, // Current selected value
                  items: _types.map((String type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Center(
                        child: Text(
                          type,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black87),

                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedType = newValue; // Update the selected value
                    });
                  },
                ),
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
                      color: _image == null ? Colors.grey[300] : null,
                      // Light grey if no image
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.teal, width: 2), // Border color
                    ),
                    child: _image == null
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt,
                              size: 40, color: Colors.teal),
                          // Camera icon
                          const SizedBox(height: 8),
                          Text('Tap to pick an image',
                              style: TextStyle(color: Colors.teal)),
                          // Instruction text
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

              // Button to add brand
              Center(
                child: ElevatedButton(
                  onPressed: _addBrand,
                  child: Text(
                    'Add Brand',
                    style: TextStyle(color: Colors.black),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent, // Changed button color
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
      // Initialize Firebase Storage with the explicit storage bucket
      FirebaseStorage storage = FirebaseStorage.instanceFor(
        bucket: 'ternolpaints.appspot.com', // Replace with the correct bucket
      );
      // Create a unique file name
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();

      // Reference to Firebase Storage
      Reference ref = storage.ref().child('brands/$fileName');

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

  // Function to add brand to Firestore
  void _addBrand() async {
    if (brandController.text.isEmpty || _selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a brand name and select a type'),duration: Duration(seconds: 1),),
      );
      return;
    }

    // Check if the brand name already exists
    bool brandExists = await _checkBrandExists(brandController.text);
    if (brandExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Brand name already exists. Please choose a different name.'),duration: Duration(seconds: 1)),
      );
      return; // Stop the function if brand name exists
    }

    String imageUrl = '';

    // Upload the image to Firebase Storage and get the URL
    if (_image != null) {
      imageUrl = await uploadImageToFirebase(_image!);
      if (imageUrl.isEmpty) {
        // If image URL is empty, show an error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image'),duration: Duration(seconds: 1)),
        );
        return; // Stop the function if image upload fails
      }
    }

    // Add brand details to Firestore
    FirebaseFirestore.instance.collection('brands').add({
      'name': brandController.text,
      'type': _selectedType, // Add the selected type (Paint or Hardware)
      'imageUrl': imageUrl, // Image URL from Firebase Storage
    }).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Brand added successfully'),duration: Duration(seconds: 1)),
      );
      Navigator.pop(context); // Go back to the previous screen after adding
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add brand: $error'),duration: Duration(seconds: 1)),
      );
    });
  }

  // Function to check if the brand already exists in Firestore
  Future<bool> _checkBrandExists(String brandName) async {
    final QuerySnapshot result = await FirebaseFirestore.instance
        .collection('brands')
        .where('name', isEqualTo: brandName)
        .get();
    final List<DocumentSnapshot> documents = result.docs;

    // Return true if the brand already exists, otherwise false
    return documents.isNotEmpty;
  }
}
