import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class UpdateBrandScreen extends StatefulWidget {
  final String brandId;

  const UpdateBrandScreen({Key? key, required this.brandId}) : super(key: key);

  @override
  _UpdateBrandScreenState createState() => _UpdateBrandScreenState();
}

class _UpdateBrandScreenState extends State<UpdateBrandScreen> {
  final TextEditingController brandController = TextEditingController();
  File? _image; // Variable to hold the selected image file
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchBrandDetails();
  }

  Future<void> _fetchBrandDetails() async {
    DocumentSnapshot brandDoc = await FirebaseFirestore.instance.collection('brands').doc(widget.brandId).get();
    brandController.text = brandDoc['name'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Update Brand',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
        centerTitle: true,
        backgroundColor: AppTheme.darkBlue, // Change to your app theme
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

              // Display selected image in a styled container or show camera icon if no image is selected
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(
                      color: _image == null ? Colors.grey[300] : null,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal, width: 2), // Border color
                    ),
                    child: _image == null
                        ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 40, color: Colors.teal),
                          const SizedBox(height: 8),
                          Text('Tap to pick an image',
                              style: TextStyle(color: Colors.teal)),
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

              // Button to update brand
              Center(
                child: ElevatedButton(
                  onPressed: _updateBrand,
                  child: Text(
                      'Update Brand', style: TextStyle(color: Colors.black)),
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

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path); // Save the selected image
      });
    }
  }

  Future<String> uploadImageToFirebase(File image) async {
    try {
      FirebaseStorage storage = FirebaseStorage.instanceFor(bucket: 'ternolpaints.appspot.com');
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = storage.ref().child('brands/$fileName');
      await ref.putFile(image);
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return '';
    }
  }

  void _updateBrand() async {
    if (brandController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter a brand name'),duration: Duration(seconds: 1),));
      return;
    }

    String imageUrl = '';

    // Upload the image if selected
    if (_image != null) {
      imageUrl = await uploadImageToFirebase(_image!);
      if (imageUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to upload image'),duration: Duration(seconds: 1)));
        return;
      }
    }

    // Update brand details in Firestore
    await FirebaseFirestore.instance.collection('brands').doc(widget.brandId).update({
      'name': brandController.text,
      'imageUrl': imageUrl.isNotEmpty ? imageUrl : null, // Only update image URL if there's a new image
    }).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Brand updated successfully'),duration: Duration(seconds: 1)));
      Navigator.pop(context); // Go back to the previous screen
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update brand: $error'),duration: Duration(seconds: 1)));
    });
  }
}
