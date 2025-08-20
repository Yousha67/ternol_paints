import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecommendationsPage extends StatefulWidget {
  @override
  _RecommendationsPageState createState() => _RecommendationsPageState();
}

class _RecommendationsPageState extends State<RecommendationsPage> {
  List<Map<String, dynamic>> recommendedPaints = [];
  List<Map<String, dynamic>> recommendedHardware = [];

  // User Filters
  String selectedRoom = "Bedroom";  // Default Room
  String selectedCategory = "Exterior";  // Default Paint Category

  final List<String> roomTypes = ["Bedroom", "Living Room", "Kitchen", "Bathroom"];
  final List<String> paintCategories = ["Interior", "Exterior", "Wood Care", "Oil-Based"];

  @override
  void initState() {
    super.initState();
    _fetchRecommendations(); // Fetch recommendations when page loads
  }

  void _fetchRecommendations() async {
    try {
      // Fetch Paint Recommendations based on selected category & room type
      QuerySnapshot paintSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('type', isEqualTo: 'Paint')
          .where('category', isEqualTo: selectedCategory)
          .limit(6)
          .get();

      // Fetch Hardware Recommendations related to paints
      QuerySnapshot hardwareSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('type', isEqualTo: 'Hardware')
          .limit(6)
          .get();

      setState(() {
        recommendedPaints = paintSnapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList();

        recommendedHardware = hardwareSnapshot.docs
            .map((doc) => doc.data() as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      print("Error fetching recommendations: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recommended Products'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Room Type Filter
              Text("Select Room Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildDropdown(roomTypes, selectedRoom, (value) {
                setState(() {
                  selectedRoom = value!;
                  _fetchRecommendations();
                });
              }),

              SizedBox(height: 10),

              // 🔹 Paint Category Filter
              Text("Select Paint Category", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              _buildDropdown(paintCategories, selectedCategory, (value) {
                setState(() {
                  selectedCategory = value!;
                  _fetchRecommendations();
                });
              }),

              SizedBox(height: 20),

              // 🔹 Paint Recommendations
              Text("Recommended Paints", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildGrid(recommendedPaints),

              SizedBox(height: 20),

              // 🔹 Hardware Recommendations
              Text("Recommended Hardware", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              _buildGrid(recommendedHardware),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Dropdown Filter Widget
  Widget _buildDropdown(List<String> items, String selectedValue, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      ),
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down, color: Colors.black),
      onChanged: onChanged,
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item, style: TextStyle(fontSize: 14)),
        );
      }).toList(),
    );
  }

  // 🔹 Grid View for Products
  Widget _buildGrid(List<Map<String, dynamic>> products) {
    return products.isEmpty
        ? Center(child: Text("No recommendations found", style: TextStyle(color: Colors.red)))
        : GridView.builder(
      physics: NeverScrollableScrollPhysics(), // Prevents scrolling conflict
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 items per row
        childAspectRatio: 0.75, // Aspect ratio for better spacing
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        var product = products[index];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Column(
            children: [
              Expanded(
                child: product['imageUrl'] != null
                    ? Image.network(product['imageUrl'], fit: BoxFit.cover, width: double.infinity)
                    : Icon(Icons.image, size: 60, color: Colors.grey),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(product['title'], style: TextStyle(fontWeight: FontWeight.bold)),
                    Text("${product['brand']} - ${product['category']}", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
