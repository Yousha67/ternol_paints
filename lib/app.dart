import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:ternol_paints/components/drawer.dart';
import 'package:ternol_paints/login/flutter_login.dart';
import 'package:ternol_paints/login/sign_up.dart';
import 'package:ternol_paints/themes/app_theme.dart';
import 'package:ternol_paints/themes/package_theme.dart';
import 'package:ternol_paints/themes/theme_provider.dart';

class FodaApp extends StatefulWidget {
  FodaApp({Key? key}) : super(key: key);

  @override
  State<FodaApp> createState() => _FodaAppState();
}

class _FodaAppState extends State<FodaApp> {
  var auth = FirebaseAuth.instance;
  var isLogin = false;

  checkIfLogin() async {
    auth.authStateChanges().listen((User? user) {
      if (user != null && mounted) {
        setState(() {
          isLogin = true;
        });
      }
    });
  }

  @override
  void initState() {
    checkIfLogin();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to theme changes via ThemeProvider
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light, // Corrected theme application
      theme: AppTheme1.lightTheme,
      darkTheme: AppTheme1.darkTheme, // Define both themes for automatic switching
      debugShowCheckedModeBanner: false,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (widget, animation) {
          return FadeTransition(opacity: animation, child: widget);
        },
        child: isLogin
            ? const DrawerMenu(key: ValueKey('drawer'))
            : AuthScreen(key: ValueKey('auth')),
      ),
    );
  }
}
