import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import '../ai_model/wall_segmentation_service.dart';

class WallSegmentationScreen extends StatefulWidget {
  @override
  _WallSegmentationScreenState createState() => _WallSegmentationScreenState();
}

class _WallSegmentationScreenState extends State<WallSegmentationScreen> {
  File? _selectedImage;
  img.Image? _segmentedImage;
  WallSegmentationService _segmentationService = WallSegmentationService();
  int _selectedColor = 0xFF0000FF; // Default Blue
  bool _isProcessing = false;  // Flag for loading indicator

  // 🔹 Pick Image from Gallery
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _segmentedImage = null;
      });
    }
  }

  // 🔹 Apply Wall Segmentation & Color Overlay
  Future<void> _applySegmentation() async {
    if (_selectedImage != null) {
      setState(() {
        _isProcessing = true;  // Start loading
      });

      try {
        img.Image processedImage = await _segmentationService.segmentWalls(_selectedImage!, _selectedColor);
        setState(() {
          _segmentedImage = processedImage;
        });
      } catch (e) {
        print("❌ Error during segmentation: $e");
        // Display an error message to the user
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Error"),
            content: Text("An error occurred while processing the image. Please try again."),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("OK"),
              ),
            ],
          ),
        );
      } finally {
        setState(() {
          _isProcessing = false;  // Stop loading
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSegmentationModel();
  }

  void _loadSegmentationModel() async {
    await _segmentationService.loadModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI-Powered Wall Segmentation")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(height: 20),
            _selectedImage == null
                ? Text("No Image Selected", style: TextStyle(fontSize: 16))
                : _segmentedImage == null
                ? Image.file(_selectedImage!)
                : Image.memory(Uint8List.fromList(img.encodeJpg(_segmentedImage!))),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pickImage,
              child: Text("Select Image"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24)),
            ),

            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _applySegmentation,
              child: _isProcessing
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Apply Segmentation"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24)),
            ),

            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _colorOption(Colors.red, 0xFFFF0000),
                _colorOption(Colors.green, 0xFF00FF00),
                _colorOption(Colors.blue, 0xFF0000FF),
                _colorOption(Colors.yellow, 0xFFFFFF00),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Color Selector Widget
  Widget _colorOption(Color color, int hexValue) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColor = hexValue;
        });
      },
      child: Container(
        margin: EdgeInsets.all(5),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 2),
        ),
      ),
    );
  }
}
