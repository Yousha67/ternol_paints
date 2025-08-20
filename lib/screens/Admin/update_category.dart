import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class UpdateCategoryScreen extends StatefulWidget {
  final String categoryId;
  final Map<String, dynamic> categoryData;

  UpdateCategoryScreen({required this.categoryId, required this.categoryData});

  @override
  _UpdateProductScreenState createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateCategoryScreen> {
  late TextEditingController nameController;
  late TextEditingController brandController;
  late String selectedType;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.categoryData['name']);
    brandController = TextEditingController(text: widget.categoryData['brand']);
    selectedType = widget.categoryData['type'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Update Category',style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
        backgroundColor: AppTheme.darkBlue,
        centerTitle: true,
        elevation: 5,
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Name TextField
              TextField(
                controller: nameController,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  labelStyle: TextStyle(color: Colors.teal),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Brand TextField
              TextField(
                controller: brandController,
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: 'Brand',
                  labelStyle: TextStyle(color: Colors.teal),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Dropdown for Type
              DropdownButtonFormField<String>(
                value: selectedType,
                style: TextStyle(color: Colors.black),
                items: ['paint', 'hardware'].map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Type',
                  labelStyle: TextStyle(color: Colors.teal),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 40),

              // Update Button
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      updateCategory();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,  // Button color
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      'Update Category',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void updateCategory() {
    FirebaseFirestore.instance.collection('categories').doc(widget.categoryId).update({
      'name': nameController.text,
      'brand': brandController.text,
      'type': selectedType,
      'imageUrl': widget.categoryData['imageUrl'],  // Keeping the existing image URL
    }).then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category updated successfully'),duration: Duration(seconds: 1)),
      );
      Navigator.pop(context);
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update category: $error'),duration: Duration(seconds: 1)),
      );
    });
  }
}
