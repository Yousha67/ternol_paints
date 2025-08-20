import 'package:flutter/material.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class MyTabBar extends StatelessWidget {
  final TabController tabController;
  const MyTabBar({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return TabBar(
      controller: tabController,
      dividerColor: isDarkMode?Colors.grey[300]:Colors.black,
      dividerHeight: 2,
      isScrollable: true, // Allows better spacing on smaller screens
      labelColor: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue, // Modern blue theme for active tab
      labelStyle: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      unselectedLabelColor: isDarkMode?AppTheme1.white:AppTheme1.grey, // Softer color for inactive tabs
      indicatorColor:isDarkMode?AppTheme1.orange: AppTheme1.darkBlue, // Matches the selected tab color
      tabs: const [
        Tab(text: "All Products"),
        Tab(text: "Paints"),
        Tab(text: "Hardware"),
      ],
    );
  }
}
