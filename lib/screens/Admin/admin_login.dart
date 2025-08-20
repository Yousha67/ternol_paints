import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:ternol_paints/themes/app_theme.dart';
import 'package:ternol_paints/themes/package_theme.dart';
import 'home_admin.dart';

class AdminLogin extends StatelessWidget {
  const AdminLogin({super.key});

  Duration get loginTime => const Duration(milliseconds: 2250);

  Future<String?> _authUser(LoginData data) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection("Admin").get();
      for (var result in snapshot.docs) {
        if (result["id"] == data.name) {
          if (result["password"] == data.password) {
            return null; // Success
          } else {
            return "Incorrect Password";
          }
        }
      }
      return "Incorrect Username";
    } catch (e) {
      return "An error occurred. Please try again.";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return FlutterLogin(
      title: 'Welcome Admin 🤗',
      logo: const AssetImage('assets/images/profile.png'), // Add your logo here
      theme: LoginTheme(
        primaryColor: AppTheme1.darkBlue,
        accentColor: Colors.white,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
        cardTheme: CardTheme(
          color: isDarkMode ? AppTheme1.blackLight: Colors.white, // Adjust card color
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        buttonTheme: const LoginButtonTheme(
          backgroundColor: AppTheme1.darkBlue,
        ),
        inputTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDarkMode ? Colors.grey[800] : Colors.white, // Background color for text fields
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: BorderSide(
              color: isDarkMode ? Colors.white70 : Colors.black54, // Visible border color
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: BorderSide(
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: BorderSide(
              color: AppTheme1.darkBlue,
              width: 2.0,
            ),
          ),
          hintStyle: TextStyle(
            color: isDarkMode ? Colors.white70 : Colors.black54, // Visible hint text color
          ),
          labelStyle: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black, // Label text color
          ),
        ),
      ),
      onLogin: _authUser,
      onRecoverPassword: (_) async => "Password recovery not supported",
      onSubmitAnimationCompleted: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeAdmin()),
        );
      },
    );
  }
}
