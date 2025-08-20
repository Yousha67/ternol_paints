import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../themes/app_theme.dart';

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController sizeController = TextEditingController();

  String? selectedBrand;
  String? selectedCategory;
  String? selectedType = "Paint"; // ✅ Set default type
  List<String> types = ['Paint', 'Hardware'];

  List<String> brands = [];
  List<String> categories = [];
  File? _image;
  final ImagePicker _picker = ImagePicker();

  // List of sizes and prices
  List<Map<String, dynamic>> sizesAndPrices = [];
  List<String> roomTypes = [  "Bedroom", "Living Room", "Kitchen","Wooden Doors", "Furniture",
    "Bathroom", "Dining Room", "Hallway", "Office", "Kids Room", "Garage", "Basement", "Balcony", "Study Room",
    "Laundry Room", "Guest Room", "Storage Room", "Gym Room", "Terrace", "Home Theater", "Sunroom", "Workshop"];
  List<String> selectedSuitableRooms = [];

  List<String> paintTypes = [ "Matte Paint", "Interior Paint","Wall Putty", "Crack Fillers","All Paint Types","Sanding", "Spray Painting", "Chemical Handling","Paint Removal", "Surface Drying","Exterior Paint","Chemicals","Eggshell Paint", "Satin Paint", "Semi-Gloss Paint", "Glossy Paint", "High-Gloss Paint", "Flat Paint",
    "Oil-Based Paint", "Water-Based Paint", "Acrylic Paint", "Latex Paint", "Enamel Paint", "Chalkboard Paint", "Metallic Paint", "Anti-Mold Paint", "Textured Paint", "Epoxy Paint", "Weather-Resistant Paint",
    "Heat-Resistant Paint", "Rust-Proof Paint", "Fire-Resistant Paint", "Washable Paint", "Non-Toxic Paint", "Primer", "Undercoat", "Cement Paint", "Wood Stain", "Spray Paint"];
  List<String> selectedRecommendedPaints = [];
  @override
  void initState() {
    super.initState();
    _loadBrands();
  }

  void _loadBrands() async {
    QuerySnapshot brandSnapshot = await FirebaseFirestore.instance.collection('categories').get();
    setState(() {
      // Convert the list to a Set to remove duplicates, then back to List
      brands = brandSnapshot.docs.map((doc) => doc['brand'] as String).toSet().toList();
    });
  }

  void _updateCategories(String? brand) async {
    if (brand != null) {
      QuerySnapshot categorySnapshot = await FirebaseFirestore.instance
          .collection('categories')
          .where('brand', isEqualTo: brand)
          .get();

      setState(() {
        // Convert to Set to remove duplicates
        categories = categorySnapshot.docs.map((doc) => doc['name'] as String).toSet().toList();
        selectedCategory = null; // Reset selected category when brand changes
      });
    } else {
      setState(() {
        categories = [];
        selectedCategory = null; // Reset selected category when brand is null
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<String> uploadImageToFirebase(File image) async {
    try {
      FirebaseStorage storage = FirebaseStorage.instanceFor(bucket: 'ternolpaints.appspot.com');
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = storage.ref().child('products/$fileName');
      await ref.putFile(image);
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return '';
    }
  }

  // Function to add size and price
  void _addSizeAndPrice() {
    if (sizeController.text.isNotEmpty && priceController.text.isNotEmpty) {
      setState(() {
        sizesAndPrices.add({
          'size': sizeController.text,
          'price': double.tryParse(priceController.text) ?? 0.0
        });
        sizeController.clear();
        priceController.clear();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both size and price'),duration: Duration(seconds: 1)),
      );
    }
  }


  // Add product method
  void addProduct() async {
    if (selectedType == "Paint" && selectedSuitableRooms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one suitable room'), duration: Duration(seconds: 1)),
      );
      return;
    }

    if (selectedType == "Hardware" && selectedRecommendedPaints.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one recommended paint type'), duration: Duration(seconds: 1)),
      );
      return;
    }

    String imageUrl = await uploadImageToFirebase(_image!);

    if (imageUrl.isNotEmpty) {
      // Prepare product data
      Map<String, dynamic> productData = {
        'title': titleController.text,
        'brand': selectedBrand,
        'category': selectedCategory,
        'type': selectedType,  // Add selectedType here
        'sizes': sizesAndPrices,  // Add the sizes and prices list
        'imageUrl': imageUrl,
        if (selectedType == "Paint") 'suitable_for': selectedSuitableRooms,
        if (selectedType == "Hardware") 'recommended_for': selectedRecommendedPaints,
      };

      // Add product to Firestore
      await FirebaseFirestore.instance.collection('products').add(productData);

      // Clear the form
      titleController.clear();
      sizeController.clear();
      priceController.clear();
      setState(() {
        selectedBrand = null;
        selectedCategory = null;
        selectedType = "Paint";
        selectedSuitableRooms.clear();
        selectedRecommendedPaints.clear();
        _image = null;
        sizesAndPrices.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product added successfully!'),duration: Duration(seconds: 1)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload image. Please try again.'),duration: Duration(seconds: 1)),
      );
    }
  }

  Widget _buildRoomSelection() {
    return selectedType == "Paint"
        ? Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Suitable for:", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Container(
          height: 200, // ✅ Set height for scrollability
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black38,
          ),
          child: GridView.builder(
            physics: BouncingScrollPhysics(), // ✅ Smooth scrolling effect
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // ✅ 2 items per row
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3, // ✅ Adjust for better spacing
            ),
            itemCount: roomTypes.length,
            itemBuilder: (context, index) {
              String room = roomTypes[index];
              return ChoiceChip(
                label: Text(room),
                selected: selectedSuitableRooms.contains(room),
                onSelected: (selected) {
                  setState(() {
                    selected
                        ? selectedSuitableRooms.add(room)
                        : selectedSuitableRooms.remove(room);
                  });
                },
                labelStyle: TextStyle(color: selectedSuitableRooms.contains(room) ? Colors.white : Colors.black),
                backgroundColor: Colors.grey.shade300,
                selectedColor: Colors.blueAccent,
              );
            },
          ),
        ),
      ],
    )
        : SizedBox.shrink();
  }

  Widget _buildPaintCompatibilitySelection() {
    return selectedType == "Hardware"
        ? Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Recommended for Paint Types:", style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Container(

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.black38,
          ),
          height: 200, // ✅ Set height for smooth scrolling
          child: GridView.builder(
            physics: BouncingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // ✅ Display in 2 columns per row
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3,
            ),
            itemCount: paintTypes.length,
            itemBuilder: (context, index) {
              String paint = paintTypes[index];
              return ChoiceChip(
                label: Text(paint),
                selected: selectedRecommendedPaints.contains(paint),
                onSelected: (selected) {
                  setState(() {
                    selected
                        ? selectedRecommendedPaints.add(paint)
                        : selectedRecommendedPaints.remove(paint);
                  });
                },
                labelStyle: TextStyle(color: selectedRecommendedPaints.contains(paint) ? Colors.white : Colors.black),
                backgroundColor: Colors.grey.shade300,
                selectedColor: Colors.greenAccent,
              );
            },
          ),
        ),
      ],
    )
        : SizedBox.shrink();
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.darkBlue,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFccccff), Color(0xFFD3D3D3)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  'Enter Product Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBlue,
                  ),
                ),
                const SizedBox(height: 30),

                // Product Title
                _buildTextField(
                  controller: titleController,
                  hintText: 'Product Title',
                  icon: Icons.title,
                ),

                const SizedBox(height: 20),

                // Brand Dropdown
                _buildDropdown(
                  value: selectedBrand,
                  hint: 'Select Brand',
                  items: brands,
                  onChanged: (value) {
                    setState(() {
                      selectedBrand = value;
                      _updateCategories(value);
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Category Dropdown
                _buildDropdown(
                  value: selectedCategory,
                  hint: 'Select Category',
                  items: categories,
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Type Dropdown (new dropdown)
                _buildDropdown(
                  value: selectedType,
                  hint: 'Select Type',  // The hint for the dropdown
                  items: types,  // This is the list of types ('Paint', 'Hardware')
                  onChanged: (value) {
                    setState(() {
                      selectedType = value;  // Update selectedType when user selects a type
                      selectedSuitableRooms.clear();
                      selectedRecommendedPaints.clear();
                    });
                  },
                ),
                _buildRoomSelection(),
                _buildPaintCompatibilitySelection(),
                const SizedBox(height: 20),

                // Size and Price Fields
                _buildTextField(
                  controller: sizeController,
                  hintText: 'Size (e.g., 1L)',
                  icon: Icons.format_size,
                ),
                const SizedBox(height: 10),
                _buildTextField(
                  controller: priceController,
                  hintText: 'Price',
                  icon: Icons.attach_money,
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _addSizeAndPrice,
                  child: Text('Add Size and Price'),
                ),

                const SizedBox(height: 20),

                // List of Sizes and Prices
                if (sizesAndPrices.isNotEmpty)
                  Column(
                    children: sizesAndPrices.map((sizePrice) {
                      return ListTile(
                        title: Text('${sizePrice['size']}',style: TextStyle(color: AppTheme.blackLight),),
                        subtitle: Text('PKR:${sizePrice['price']}',style: TextStyle(color: AppTheme.blackLight),),

                      );
                    }).toList(),
                  ),

                const SizedBox(height: 20),

                // Image Upload Section
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 250,
                    width: 250,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal, width: 2),
                    ),
                    child: _image != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.cover,
                      ),
                    )
                        : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, color: Colors.teal, size: 50),
                          const SizedBox(height: 10),
                          Text('Tap to add image', style: TextStyle(color: Colors.teal)),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Add Product Button
                ElevatedButton.icon(
                  onPressed: () {
                    if (selectedBrand != null && selectedCategory != null && selectedType != null && sizesAndPrices.isNotEmpty && _image != null) {
                      addProduct();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please complete all fields'),duration: Duration(seconds: 1)),
                      );
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.greenAccent,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    elevation: 5,
                    shadowColor: Colors.black,
                  ),
                ),
                Divider()
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Custom TextField Widget
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: inputType,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black),
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      ),
    );
  }

  // Custom Dropdown Widget
  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.deepPurple.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      ),
      hint: Text(hint, style: const TextStyle(color: Colors.black54)),
      icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
      style: const TextStyle(color: Colors.black),
      onChanged: onChanged,
      dropdownColor: AppTheme.white,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(item, textAlign: TextAlign.center),
                const Divider(color: Colors.grey),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

}










