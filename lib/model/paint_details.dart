import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ternol_paints/model/paint_images.dart';
import 'package:ternol_paints/screens/paint_estimation/ai_recommendations.dart';
import 'package:ternol_paints/screens/paint_estimation/track_user_activity.dart';
import '../../themes/app_theme.dart';
import '../themes/package_theme.dart';
import 'cart_provider.dart';


class PaintDetailsPage extends StatefulWidget {
  final PaintBox selectedPaintBox;
  const PaintDetailsPage({Key? key, required this.selectedPaintBox}) : super(key: key);

  @override
  _PaintDetailsPageState createState() => _PaintDetailsPageState();
}

class _PaintDetailsPageState extends State<PaintDetailsPage> {
  String? selectedSize;
  double? selectedPrice;
  final UserActivityService _userActivityService = UserActivityService();
  final String userId = FirebaseAuth.instance.currentUser?.uid ?? "guest";

  @override
  void initState() {
    super.initState();
    if (widget.selectedPaintBox.sizesAndPrices.isNotEmpty) {
      selectedSize = widget.selectedPaintBox.sizesAndPrices[0]['size'];
      selectedPrice = widget.selectedPaintBox.sizesAndPrices[0]['price'];
    }
// ✅ Fetch liked status from Firestore
    _checkIfLiked();
    _trackUserView();  // 🔥 Track product view for AI recommendation
  }
  /// ✅ **Check if Product is Liked in Firestore**
  void _checkIfLiked() async {
    bool isProductLiked = await _userActivityService.isProductLiked(userId, widget.selectedPaintBox.title);
    setState(() {
      widget.selectedPaintBox.isLiked = isProductLiked;
    });
  }
  /// **🔥 Track Product View for AI Recommendation**
  void _trackUserView() async {
    _userActivityService.trackProductView(userId, widget.selectedPaintBox.title);
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.selectedPaintBox.title,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDarkMode ? AppTheme1.white : AppTheme1.blackLight),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 5,

      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [

            Positioned(
              top: 350,
              right: 20,
              child: IconButton(
                onPressed: () async {
                  bool newLikedStatus = !widget.selectedPaintBox.isLiked;

                  setState(() {
                    widget.selectedPaintBox.isLiked = newLikedStatus;
                  });

                  // ✅ Track like/unlike action in Firestore
                  await _userActivityService.trackLikedProduct(
                      userId,
                      widget.selectedPaintBox.title,
                      newLikedStatus
                  );
                },
                icon: Icon(
                  widget.selectedPaintBox.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: widget.selectedPaintBox.isLiked ? Colors.red : Colors.grey,
                  size: 30,
                ),
              ),
            ),




            Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Paint Image
              ClipRRect(
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20.0), bottomRight: Radius.circular(20.0)),
                child: CachedNetworkImage(
                  imageUrl: widget.selectedPaintBox.imagePath,
                  height: 350, width: double.infinity, fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 150, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),

              // 🔹 Paint Details
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow("Brand", widget.selectedPaintBox.brand, isDarkMode),
                    _buildDetailRow("Category", widget.selectedPaintBox.category, isDarkMode),
                    // ✅ Only show "Suitable For" if it has values
                    if (widget.selectedPaintBox.suitableFor.isNotEmpty)
                      _buildDetailRow("Suitable For", widget.selectedPaintBox.suitableFor, isDarkMode),

                    // ✅ Only show "Features" if it has values
                    if (widget.selectedPaintBox.features.isNotEmpty)
                      _buildDetailRow("Features", widget.selectedPaintBox.features, isDarkMode),


                    const SizedBox(height: 8),
                    Text('Available Sizes & Prices:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDarkMode ? AppTheme1.white : AppTheme1.blackLight)),
                    const SizedBox(height: 8),

                    // 🔹 Dropdown for Sizes and Prices
                    _buildSizeDropdown(),

                    const SizedBox(height: 20),

                    // 🔹 Add to Cart Button
                    _buildAddToCartButton(isDarkMode),

                    const SizedBox(height: 30),

                    // 🔥 **AI-Based Recommendations**
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text("Recommended for You", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDarkMode ? AppTheme1.white : AppTheme1.blackLight)),
                    ),
                    AIRecommendationsWidget(userId: userId), // 🔥 AI Recommendations

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),]
        ),
      ),
    );
  }

  /// **🔥 Helper Method: Build Product Detail Row**
  Widget _buildDetailRow(String label, dynamic value, bool isDarkMode) {
    if (value == null || (value is String && value.trim().isEmpty) || (value is List && value.isEmpty)) {
      return SizedBox.shrink(); // ✅ Return empty widget if no value
    }

    String displayValue = value is List ? value.join(", ") : value.toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? AppTheme1.orange : AppTheme1.blackLight,
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode ? AppTheme1.white : AppTheme1.blackLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// **🔥 Build Size Dropdown**
  Widget _buildSizeDropdown() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: DropdownButton<String>(
          value: selectedSize,
          onChanged: (newSize) {
            setState(() {
              selectedSize = newSize;
              selectedPrice = widget.selectedPaintBox.sizesAndPrices.firstWhere((item) => item['size'] == newSize)['price'];
            });
          },
          padding: EdgeInsets.symmetric(horizontal: 10),
          items: widget.selectedPaintBox.sizesAndPrices.map<DropdownMenuItem<String>>((sizePrice) {
            final size = sizePrice['size'];
            return DropdownMenuItem<String>(
              value: size,
              child: Text('$size - PKR ${sizePrice['price']}', style: const TextStyle(fontSize: 16)),
            );
          }).toList(),
          underline: const SizedBox.shrink(),
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color:isDarkMode?AppTheme1.white: Colors.black),
          dropdownColor: isDarkMode?AppTheme1.grey:Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }

  /// **🔥 Build Add to Cart Button**
  Widget _buildAddToCartButton(bool isDarkMode) {
    return Center(
      child: ElevatedButton(
        onPressed: () async{
          if (selectedSize != null && selectedPrice != null) {
            final cartItem = CartItem(
              title: widget.selectedPaintBox.title,
              selectedSize: selectedSize!,
              selectedPrice: selectedPrice!,
              imagePath: widget.selectedPaintBox.imagePath,
              sizesAndPrices: widget.selectedPaintBox.sizesAndPrices,
            );

            Provider.of<CartProvider>(context, listen: false).addToCart(cartItem, userId, context);
            // 🔥 Track product purchase in Firestore
            await _userActivityService.trackProductPurchase(userId, widget.selectedPaintBox.title);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a size.')));
          }
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
          backgroundColor: isDarkMode ? AppTheme1.orange : AppTheme1.primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text('Add to Cart', style: TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }
}
