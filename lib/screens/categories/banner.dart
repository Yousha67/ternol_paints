import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ternol_paints/themes/app_theme.dart';

import '../../themes/package_theme.dart';

class AutoScrollingBanner extends StatefulWidget {
  const AutoScrollingBanner({Key? key}) : super(key: key);

  @override
  _AutoScrollingBannerState createState() => _AutoScrollingBannerState();
}

class _AutoScrollingBannerState extends State<AutoScrollingBanner> {
  int _currentPage = 0;
  List<DocumentSnapshot> _banners = [];
  bool isLoading = true; // ✅ Track loading state

  @override
  void initState() {
    super.initState();
    _fetchBanners();
  }

  /// ✅ Fetch banners from Firestore
  Future<void> _fetchBanners() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('banners')
          .where('isVisible', isEqualTo: true)
          .get();

      if (mounted) {
        setState(() {
          _banners = snapshot.docs;
          isLoading = false; // ✅ Stop shimmer when data is loaded
        });
      }
    } catch (e) {
      print("❌ Error fetching banners: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Column(
      children: [
        if (isLoading) _buildShimmerEffect() // ✅ Show shimmer while loading
        else if (_banners.isEmpty)
          const Center(child: Text("No Banners Available", style: TextStyle(color: Colors.grey)))
        else
          Column(
            children: [
              CarouselSlider.builder(
                itemCount: _banners.length,
                itemBuilder: (context, index, realIndex) {
                  final bannerData = _banners[index].data() as Map<String, dynamic>;
                  return GestureDetector(
                    onTap: () {
                      print('🔥 Banner Clicked: ${bannerData['title'] ?? "No Title"}');
                    },
                    child: Stack(
                      children: [
                        // 🔹 Banner Image
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CachedNetworkImage(
                              imageUrl: bannerData['imageUrl'],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (context, url) => _imageShimmerEffect(),
                              errorWidget: (context, url, error) =>
                              const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                            ),
                          ),
                        ),

                        // 🔹 Gradient Overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        // 🔹 Banner Title
                        if (bannerData.containsKey('title') && bannerData['title'].toString().isNotEmpty)
                          Positioned(
                            bottom: 20,
                            left: 20,
                            child: Text(
                              bannerData['title'] ?? '',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    blurRadius: 4,
                                    color: Colors.black.withOpacity(0.1),
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 200,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 800),
                  enlargeCenterPage: true,
                  enableInfiniteScroll: true,
                  viewportFraction: 0.9,
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                ),
              ),

              const SizedBox(height: 10),

              // 🔹 Animated Dots Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 10,
                    width: _currentPage == index ? 24 : 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: _currentPage == index
                          ? isDarkMode ? AppTheme1.orange : AppTheme1.darkBlue
                          : isDarkMode ? AppTheme1.white.withOpacity(0.5) : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// ✅ **Shimmer effect while loading banners**
  Widget _buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 200,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  /// ✅ **Shimmer effect for images while loading**
  Widget _imageShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
