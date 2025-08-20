import 'package:flutter/material.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ternol_paints/components/drawer.dart';
import 'package:ternol_paints/screens/home/home.dart';
import 'package:ternol_paints/themes/app_theme.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  Duration get loginTime => Duration(milliseconds: 2250);

  final usersCollection = FirebaseFirestore.instance.collection("users");

  Future<String?> _authUser(LoginData data) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: data.name,
        password: data.password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> _signupUser(SignupData data) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: data.name!,
        password: data.password!,
      );

      String id = userCredential.user!.uid;
      await FirebaseFirestore.instance.collection('users').doc(id).set({
        'Name': data.additionalSignupData!['name'] ?? '',
        'Email': data.name,
        'Id': id,
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> _recoverPassword(String name) async {
    try {
      // Ensure the email is trimmed and in lowercase
      String formattedEmail = name.trim().toLowerCase();

      // Check if the email exists in Firestore
      final emailExists = await _checkEmailExists(formattedEmail);

      if (!emailExists) {
        return "No user found for that email";
      }

      // If email exists, send reset password email
      await FirebaseAuth.instance.sendPasswordResetEmail(email: formattedEmail);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<bool> _checkEmailExists(String email) async {
    try {
      final querySnapshot = await usersCollection.where('Email', isEqualTo: email).get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print("Error checking email existence: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return FlutterLogin(
      title: 'Ternol Paints',
      theme: LoginTheme(
        primaryColor: AppTheme1.darkBlue,
        accentColor: AppTheme.white,
        titleStyle: TextStyle(
          color: AppTheme.white,
          fontSize: 24,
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
      onSignup: _signupUser,
      onRecoverPassword: _recoverPassword,
      onSubmitAnimationCompleted: () {
        if(mounted){
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DrawerMenu()),
        );}
      },
      additionalSignupFields: [
        UserFormField(keyName: 'name', displayName: 'Full Name'),
      ],
    );
  }
}
