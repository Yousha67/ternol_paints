class PaintBox {
  final String imagePath;
  final String title;
  final String brand;
  final String type;
  final String category; // 🔥 NEW: Paint category
  final List<String> suitableFor; // 🔥 NEW: Suitable rooms/surfaces
  final List<String> features; // 🔥 NEW: Features like washable, anti-mold
  bool isLiked; // ✅ New Field for Like Button
  final List<Map<String, dynamic>> sizesAndPrices;

  PaintBox({
    required this.imagePath,
    required this.title,
    required this.brand,
    required this.type,
    required this.category, // 🔥 Include category
    required this.suitableFor, // 🔥 Include suitability
    required this.features, // 🔥 Include features
    this.isLiked = false, // Default value is false (not liked)
    required this.sizesAndPrices,
  });

 /* // **🔥 Convert Firestore Document to `PaintBox` Object**
  factory PaintBox.fromFirestore(Map<String, dynamic> data) {
    return PaintBox(
      imagePath: data['imageUrl'] ?? '',
      title: data['title'] ?? 'Unknown',
      brand: data['brand'] ?? 'Unknown',
      type: data['type'] ?? 'Paint',
      category: data['category'] ?? 'Uncategorized', // 🔥 Fetch from Firestore
      suitableFor: List<String>.from(data['suitable_for'] ?? []), // 🔥 Fetch from Firestore
      features: List<String>.from(data['features'] ?? []), // 🔥 Fetch from Firestore
      sizesAndPrices: List<Map<String, dynamic>>.from(data['sizes'] ?? []),
    );
  }*/
}
