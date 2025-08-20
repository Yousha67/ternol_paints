import 'package:flutter/material.dart';
import 'package:hidden_drawer_menu/hidden_drawer_menu.dart';
import 'package:ternol_paints/ai_model/wall_segmentation_screen.dart';
import 'package:ternol_paints/model/profile.dart';
import 'package:ternol_paints/screens/home/home.dart';
import 'package:ternol_paints/screens/paint_estimation/recommendation_page.dart';
import 'package:ternol_paints/screens/paint_estimation/unit_convertor.dart';
import 'package:ternol_paints/screens/paint_estimation/paint_estimation.dart';
import 'package:ternol_paints/themes/package_theme.dart';

import '../model/about_cart.dart';
import '../model/about_us.dart';
import '../model/order_confirmation.dart';
import '../screens/Admin/admin_login.dart';

class DrawerMenu extends StatefulWidget {
  const DrawerMenu({super.key});

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  late List<ScreenHiddenDrawer> _pages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Now we can safely access the theme
    final theme = Theme.of(context);
    _pages = [
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🏠 Home",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        const HomePage(),
      ),

      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "👤 Profile",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        const Profile(),
      ),

      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "💰 Paint  Estimator",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        PaintEstimatorScreen(),
      ),

      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🔄 Unit Converter",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        UnitConverterScreen(),
      ),

      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🖼️ Virtual Wall Styler",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        WallSegmentationScreen(),
      ),

      // ✅ New Recommendations Page Entry
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🎨 Suggestions",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        RecommendationsPage(), // ✅ Navigate to Recommendations Page
      ),
/*
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🎨 Wall Segmentation",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        WallSegmentationScreen(), // ✅ Navigate to Recommendations Page
      ),
*/
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🛒 Order Confirmation",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        const OrderConfirmationPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "ℹ️ About Us",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        const AboutUsPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🛍️ About Cart",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        CartInfoPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "🔑 Admin Page",
          baseStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
          selectedStyle: TextStyle(
            color: theme.brightness == Brightness.dark ? AppTheme1.orange : Colors.blueAccent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          colorLineSelected: theme.brightness == Brightness.dark ? AppTheme1.orange  : Colors.blueAccent,
        ),
        AdminLogin(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);


    return HiddenDrawerMenu(
      screens: _pages,
      initPositionSelected: 0,
      backgroundColorMenu: theme.scaffoldBackgroundColor, // Light background for menu
      slidePercent: 65.0, // Smoother drawer effect
      contentCornerRadius: 20.0, // Softer, rounded corners
    );
  }
}
