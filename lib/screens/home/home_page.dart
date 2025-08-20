/*import 'package:flutter/material.dart';
import 'package:hidden_drawer_menu/hidden_drawer_menu.dart';
import 'package:ternol_paints/model/profile.dart';
import 'package:ternol_paints/screens/home/home.dart';

class DrawerMenu extends StatefulWidget {
  const DrawerMenu({super.key});

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  late List<ScreenHiddenDrawer> _pages;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    _pages = [
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "Home Page",
          baseStyle: TextStyle(color: colorScheme.onSurface, fontSize: 18),
          selectedStyle: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold),
          colorLineSelected: colorScheme.primary,
        ),
        const HomePage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "Profile Page",
          baseStyle: TextStyle(color: colorScheme.onSurface, fontSize: 18),
          selectedStyle: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold),
          colorLineSelected: colorScheme.primary,
        ),
        const Profile(),
      ),
    ];

    return HiddenDrawerMenu(
      screens: _pages,
      initPositionSelected: 0,
      backgroundColorMenu: theme.colorScheme.primary,
      slidePercent: 60.0,
    );
  }
}
*/