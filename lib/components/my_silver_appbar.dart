import 'package:flutter/material.dart';
import 'package:ternol_paints/model/cart_page.dart';
import 'package:ternol_paints/screens/home/search_screen.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class MySilverAppbar extends StatefulWidget {
  final Widget title;
  final Widget child;

  const MySilverAppbar({super.key, required this.title, required this.child});

  @override
  State<MySilverAppbar> createState() => _MySilverAppbarState();
}

class _MySilverAppbarState extends State<MySilverAppbar> {
  double _opacity = 1.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: MediaQuery.of(context).size.height/1.25,
      pinned: true,
      floating: false,
      collapsedHeight: 100,
      centerTitle: false,
      backgroundColor: theme.scaffoldBackgroundColor, // Light background
      elevation: 2,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          // Adjust opacity based on scroll position
          double newOpacity = (constraints.maxHeight - 100) / 550;

          // Delay setState until after the current frame has been built
          if (newOpacity != _opacity) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                _opacity = newOpacity.clamp(0.0, 1.0);
              });
            });
          }

          return FlexibleSpaceBar(
            background: AnimatedOpacity(
              duration: Duration(milliseconds: 300),
              opacity: _opacity > 0.2 ? _opacity : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [isDarkMode?Colors.black:Colors.blue[100]!,isDarkMode?Colors.black12: Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: widget.child,
              ),
            ),
            title: AnimatedOpacity(
              duration: Duration(milliseconds: 400),
              opacity: _opacity > 0.2 ? _opacity : 1.0,
              child: Transform.scale(
                scale: 0.9 + (_opacity * 0.1), // Scale effect
                child: widget.title,

              ),
            ),
            centerTitle: true,
            titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            expandedTitleScale: 1.2,
          );
        },
      ),
      actions: [
        _animatedIcon(
          icon: Icons.search_outlined,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SearchScreen())),

        ),
        _animatedIcon(
          icon: Icons.shopping_cart,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage())),
        ),
      ],
    );
  }

  /// Custom Animated Icon Button
  Widget _animatedIcon({required IconData icon, required VoidCallback onTap}) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDarkMode?AppTheme1.grey:Colors.white.withOpacity(0.8),
            boxShadow: [
              BoxShadow(color: isDarkMode?Colors.transparent:Colors.black12, blurRadius: 5, spreadRadius: 1),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Icon(icon, size: 28, color:isDarkMode?AppTheme1.orange: AppTheme1.darkBlue),
          ),
        ),
      ),
    );
  }
}
