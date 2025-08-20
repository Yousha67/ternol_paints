import 'dart:io';
import 'package:firebase_ml_model_downloader/firebase_ml_model_downloader.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class MLModelLoader {
  static Future<File> downloadMLModel() async {
    try {
      // Attempt to download the model
      final model = await FirebaseModelDownloader.instance.getModel(
        "wall_segmentation",  // ✅ Firebase Model Name
        FirebaseModelDownloadType.localModelUpdateInBackground,
      );

      // Return the model file if download is successful
      return File(model.file.path);
    } catch (e) {
      // Handle download failure
      throw Exception("Failed to download ML model: $e");
    }
  }

  static Future<Interpreter?> loadModel() async {
    try {
      // Check if the model file already exists locally
      File modelFile = await downloadMLModel();
      if (!await modelFile.exists()) {
        throw Exception("Model file does not exist at the expected path.");
      }

      // Load the model using the TFLite Interpreter
      Interpreter interpreter = await Interpreter.fromFile(modelFile);
      return interpreter;
    } catch (e) {
      // Handle model loading failure
      print("❌ Error while loading model: $e");
      return null;  // Returning null if loading fails
    }
  }
}
