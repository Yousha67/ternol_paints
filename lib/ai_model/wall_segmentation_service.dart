import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_ml_model_downloader/firebase_ml_model_downloader.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class WallSegmentationService {
  late Interpreter _interpreter;
  bool _isLoaded = false;

  Future<void> loadModel() async {
    final model = await FirebaseModelDownloader.instance.getModel(
      "wall_segmentation", // Your Firebase ML model name
      FirebaseModelDownloadType.localModelUpdateInBackground,
    );

    final modelPath = model.file.path;
    _interpreter = await Interpreter.fromFile(File(modelPath));

    // Debugging input/output shapes
    var inputShape = _interpreter.getInputTensor(0).shape;
    var outputShape = _interpreter.getOutputTensor(0).shape;
    print("✅ Model expects input shape: $inputShape");
    print("✅ Model returns output shape: $outputShape");

    _isLoaded = true;
  }

  Future<img.Image> segmentWalls(File imageFile, int newColor, {double threshold = 0.5}) async {
    if (!_isLoaded) throw Exception("Model not loaded");

    // Decode and resize image to 257x257
    img.Image? inputImage = img.decodeImage(await imageFile.readAsBytes());
    if (inputImage == null) throw Exception("❌ Failed to decode image");

    // Log the original dimensions
    print("Original Image Dimensions: ${inputImage.width}x${inputImage.height}");

    inputImage = img.copyResize(inputImage, width: 257, height: 257); // Resize image
    print("Resized Image Dimensions: ${inputImage.width}x${inputImage.height}");

    // Normalize the input image for model compatibility (values between 0 and 1)
    var inputBuffer = List.generate(1, (_) =>
        List.generate(257, (y) =>
            List.generate(257, (x) {
              var pixel = inputImage!.getPixel(x, y);
              return [
                img.getRed(pixel) / 255.0,   // Normalize Red channel
                img.getGreen(pixel) / 255.0, // Normalize Green channel
                img.getBlue(pixel) / 255.0,  // Normalize Blue channel
              ];
            })
        )
    );

    // Prepare correct output buffer [1, 257, 257, 21]
    var outputBuffer = List.generate(1, (_) =>
        List.generate(257, (_) =>
            List.generate(257, (_) =>
                List.filled(21, 0.0)
            )
        )
    );

    // Run model inference
    _interpreter.run(inputBuffer, outputBuffer);

    // Copy original image for output
    img.Image outputImage = img.Image.from(inputImage);

    // Class labels for the detected objects
    final classLabels = {
      0: 'Background',
      1: 'Aeroplane',
      2: 'Bicycle',
      3: 'Bird',
      4: 'Boat',
      5: 'Bottle',
      6: 'Bus',
      7: 'Car',
      8: 'Cat',
      9: 'Chair',
      10: 'Cow',
      11: 'Dining Table',
      12: 'Dog',
      13: 'Horse',
      14: 'Motorbike',
      15: 'Person', // Old class index for "Person"
      16: 'Potted Plant',
      17: 'Sheep',
      18: 'Sofa',
      19: 'Train',
      20: 'TV Monitor',
      21: 'Wall', // Adjusted to the correct class index for Wall
    };

    // Detected class indices set for debugging
    Set<int> detectedClasses = {};

    // Count walls detected for debugging
    int wallCount = 0;

    // Loop through and color only wall pixels (class 21)
    for (int y = 0; y < 257; y++) {
      for (int x = 0; x < 257; x++) {
        int bestClass = 0;
        double maxScore = -double.infinity;

        // Check the scores for all 21 classes (model output is class probabilities)
        // Find the best class with the highest score
        for (int c = 0; c < 21; c++) {
          double score = outputBuffer[0][y][x][c];
          if (score > maxScore) {
            maxScore = score;
            bestClass = c;
          }
        }

        // Only process pixels with confidence above the threshold
        if (maxScore > threshold) {
          print("Detected class at [$x,$y]: ${classLabels[bestClass]} with score: $maxScore");

          // Add the detected class to the detectedClasses set
          detectedClasses.add(bestClass);

          // If it's the "Wall" class (ID 21), color the pixel
          if (bestClass == 21) {
            wallCount++; // Increment wall count
            int orig = outputImage.getPixel(x, y);

            // Extract original pixel color
            int r1 = img.getRed(orig);
            int g1 = img.getGreen(orig);
            int b1 = img.getBlue(orig);

            // Extract selected color to overlay (new color)
            int r2 = img.getRed(newColor);
            int g2 = img.getGreen(newColor);
            int b2 = img.getBlue(newColor);

            // Blend original wall color with new color (50% each)
            int r = ((r1 * 0.5) + (r2 * 0.5)).toInt();
            int g = ((g1 * 0.5) + (g2 * 0.5)).toInt();
            int b = ((b1 * 0.5) + (b2 * 0.5)).toInt();

            // Apply blended color to the wall pixel
            outputImage.setPixel(x, y, img.getColor(r, g, b));
          }
        }
      }
    }

    // Log number of walls detected for debugging
    print("✅ Total wall pixels detected: $wallCount");

    // Log detected class indices for debugging
    print("Detected class indices: $detectedClasses");

    return outputImage;
  }
}
