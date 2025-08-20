import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ternol_paints/model/paint_details.dart';
import 'package:ternol_paints/model/paint_images.dart';
import 'package:ternol_paints/themes/package_theme.dart';


class AIRecommendationsWidget extends StatefulWidget {
  final String userId;

  const AIRecommendationsWidget({Key? key, required this.userId}) : super(key: key);

  @override
  _AIRecommendationsWidgetState createState() => _AIRecommendationsWidgetState();
}

class _AIRecommendationsWidgetState extends State<AIRecommendationsWidget> {
  List<Map<String, dynamic>> recommendedProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRecommendations();
  }

  /// **🔥 Fetch AI-Based Recommendations**
  Future<void> _fetchRecommendations() async {
    try {
      print("🚀 Fetching AI Recommendations for User: ${widget.userId}");

      DocumentSnapshot userActivity = await FirebaseFirestore.instance
          .collection('user_activity')
          .doc(widget.userId)
          .get();

      if (!userActivity.exists) {
        print("🚨 No user activity found for ${widget.userId}");
        setState(() => isLoading = false);
        return;
      }

      Map<String, dynamic> userData = userActivity.data() as Map<String, dynamic>? ?? {};
      List<String> viewedProducts = List<String>.from(userData['viewed_products'] ?? []);
      List<String> likedProducts = List<String>.from(userData['liked_products'] ?? []);
      List<String> purchasedProducts = List<String>.from(userData['purchased_products'] ?? []);

      Set<String> allProductIds = {...viewedProducts, ...likedProducts, ...purchasedProducts};
      print("📌 Fetching Recommendations for IDs: $allProductIds");

      if (allProductIds.isEmpty) {
        setState(() => isLoading = false);
        return;
      }

      List<String> productIdsToQuery = allProductIds.take(10).toList();
      QuerySnapshot productSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where(FieldPath.documentId, whereIn: productIdsToQuery)
          .get();

      print("✅ Found ${productSnapshot.docs.length} recommended products");

      if (mounted) {
        setState(() {
          recommendedProducts = productSnapshot.docs.map((doc) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
            return data;
          }).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      print("❌ Error fetching recommendations: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (recommendedProducts.isEmpty) {
      return Center(
        child: Text("No recommendations available", style: TextStyle(color: Colors.grey)),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        childAspectRatio: 0.6,
      ),
      itemCount: recommendedProducts.length,
      itemBuilder: (context, index) {
        var product = recommendedProducts[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => PaintDetailsPage(
                  selectedPaintBox: PaintBox(
                    title: product['title'] ?? 'Unknown',
                    imagePath: product['imageUrl'] ?? '',
                    brand: product['brand'] ?? 'No brand',
                    type: product['type'] ?? 'Unknown',
                    category: product['category'] ?? 'Uncategorized',
                    suitableFor: List<String>.from(product['suitable_for'] ?? []),
                    features: List<String>.from(product['features'] ?? []),
                    sizesAndPrices: List<Map<String, dynamic>>.from(
                      product['sizes'] ?? [{'size': 'N/A', 'price': 0.0}],
                    ),
                  ),
                ),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  var tween = Tween(begin: Offset(1.0, 0.0), end: Offset.zero)
                      .chain(CurveTween(curve: Curves.easeInOut));

                  return SlideTransition(position: animation.drive(tween), child: child);
                },
              ),
            );
          },
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
            elevation: 5,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.0),
                color: isDarkMode ? AppTheme1.grey : AppTheme1.darkBlue,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(topRight: Radius.circular(12), topLeft: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: product['imageUrl'] ?? '',
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const CircularProgressIndicator(),
                      errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image, size: 60, color: Colors.grey),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      product['title'] ?? 'Unknown Product',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDarkMode ? AppTheme1.white : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: [
                      if (product['sizes'] != null && product['sizes'].isNotEmpty)
                        Text(
                          '${product['sizes'][0]['size']}: PKR ${product['sizes'][0]['price']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode ? AppTheme1.white : Colors.white,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
