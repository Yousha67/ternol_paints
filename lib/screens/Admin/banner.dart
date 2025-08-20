import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class BannerAdminPage extends StatefulWidget {
  @override
  _BannerAdminPageState createState() => _BannerAdminPageState();
}

class _BannerAdminPageState extends State<BannerAdminPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instanceFor(bucket: 'ternolpaints.appspot.com');
  final ImagePicker _picker = ImagePicker();
  List<DocumentSnapshot> _banners = [];

  @override
  void initState() {
    super.initState();
    _fetchBanners(); // Fetch existing banners from Firestore on initialization
  }

  // Fetch banners from Firestore
  Future<void> _fetchBanners() async {
    final snapshot = await _firestore.collection('banners').get();
    setState(() {
      _banners = snapshot.docs; // Update the list of banners
    });
  }

  // Upload a new banner image
  Future<void> _uploadBanner() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return; // Exit if no image is selected

    // Upload the image to Firebase Storage
    final fileName = image.name;
    final ref = _storage.ref().child('banners/$fileName');
    await ref.putFile(File(image.path));

    // Get the download URL
    final imageUrl = await ref.getDownloadURL();

    // Add banner to Firestore with default visibility set to true
    await _firestore.collection('banners').add({
      'imageUrl': imageUrl,
      'isVisible': true,
    });

    _fetchBanners(); // Refresh banner list
  }

  // Delete a banner from Firestore
  Future<void> _deleteBanner(String bannerId) async {
    await _firestore.collection('banners').doc(bannerId).delete();
    _fetchBanners(); // Refresh banner list
  }

  // Toggle visibility of a banner
  Future<void> _toggleVisibility(String bannerId, bool isVisible) async {
    await _firestore.collection('banners').doc(bannerId).update({'isVisible': !isVisible});
    _fetchBanners(); // Refresh banner list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Banners', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.darkBlue, // Match your theme color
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
        child: Padding(
          padding: const EdgeInsets.all(16.0), // Add padding around the content
          child: Column(
            children: [
              // Button to upload new banners
              ElevatedButton(
                onPressed: _uploadBanner,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent, // Use theme color for the button
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Upload Banner', style: TextStyle(fontSize: 16, color: Colors.black)),
              ),
              const SizedBox(height: 20), // Space between button and list
              Expanded(
                child: ListView.builder(
                  itemCount: _banners.length,
                  itemBuilder: (context, index) {
                    final banner = _banners[index];
                    return Card(
                      color: AppTheme.white,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8), // Rounded corners for image
                          child: CachedNetworkImage(imageUrl:banner['imageUrl'], width: 70, height: 70, fit: BoxFit.cover,   placeholder: (context, url) => const CircularProgressIndicator(),
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 60, color: Colors.grey),),
                        ),
                        title: Text(banner['imageUrl'], overflow: TextOverflow.ellipsis, maxLines: 2,style: TextStyle(color: AppTheme.blackLight),),
                        subtitle: Text('Visible: ${banner['isVisible'] ? 'Yes' : 'No'}', style: TextStyle(color: AppTheme.black,fontWeight: FontWeight.bold,fontSize: 15)),
                        trailing: Switch(
                          value: banner['isVisible'],
                          onChanged: (value) => _toggleVisibility(banner.id, banner['isVisible']),
                        ),
                        onLongPress: () => _deleteBanner(banner.id), // Long press to delete
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
