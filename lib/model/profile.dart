import 'package:animate_do/animate_do.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ternol_paints/login/authentication_service.dart';
import 'package:ternol_paints/login/flutter_login.dart';
import 'package:ternol_paints/model/const.dart';
import 'package:ternol_paints/themes/theme_provider.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String userName = '';
  String userEmail = '';
  bool isDay = true;
  double chainHeight = chainInitialHeight;
  bool isHoldingHandle = false;
  String textContent = 'Discipline is key to mastery';
  double textOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      setState(() {
        userName = userData['Name'] ?? 'No Name';
        userEmail = userData['Email'] ?? 'No Email';
      });
    }
  }

  void _updateAllStates(ThemeProvider themeProvider) {
    setState(() {
      if (isHoldingHandle) isHoldingHandle = false;
      if (chainHeight > chainInitialHeight * 1.5) {
        isDay = !isDay;
        textContent = isDay
            ? 'Discipline is key to mastery'
            : 'In Shadows find\nyour Brilliance';
        themeProvider.toggleTheme();
      }
      chainHeight = chainInitialHeight;
      textOpacity = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);
    bool isDarkMode = themeProvider.isDarkMode; // Use themeProvider instead
    isDay = !isDarkMode; // Set isDay based on theme state
    return Scaffold(
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Background Image
          Positioned.fill(
            child: AnimatedContainer(
              duration: animationDuration,
              curve: animationCurve,
              decoration: BoxDecoration(
                color: isDay ? dayBGColor : nightBGColor,
                image: DecorationImage(
                  image: AssetImage(isDay
                      ? 'assets/images/day.jpg'
                      : 'assets/images/night.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Sun & Moon with Rope
          Positioned(
            top: 60,
            right: 20,
            child: Column(
              children: [
                AnimatedContainer(
                  width: 100,
                  height: 80,
                  duration: animationDuration,
                  curve: animationCurve,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDay ? sunColor : moonColor, // Sun is yellow, Moon is white
                  ),
                  child: isDay
                      ? null
                      : Stack(
                    children: [
                      // Crescent effect: Offset dark circle to create the shadow
                      Positioned(
                        right: -10,
                        child: Container(
                          width: 90, // Slightly smaller than full moon
                          height: 70, // Same height as moon

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(image: AssetImage('assets/images/night_half.png'),fit: BoxFit.cover)
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                AnimatedContainer(
                  duration: isHoldingHandle
                      ? chainHandleHoldDuration
                      : chainHandleReleaseDuration,
                  curve: chainHandleAnimationCurve,
                  height: chainHeight,
                  width: 2,
                  color: isDay ? sunColor : moonColor,
                ),
                GestureDetector(
                  onVerticalDragUpdate: (dragDetails) {
                    setState(() {
                      if (!isHoldingHandle) isHoldingHandle = true;
                      // Limit the handle movement
                      double newHeight = chainHeight + (dragDetails.primaryDelta ?? 0);
                      if (newHeight >= chainInitialHeight && newHeight <= chainInitialHeight * 2.5) {
                        chainHeight = newHeight;
                        textOpacity = 0.5;
                      }
                    });
                  },
                  onVerticalDragEnd: (_) => _updateAllStates(themeProvider),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDay ? sunColor : moonColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
// Instruction Text for Theme Switching
          Positioned(
            top: 40, // Adjust positioning near the handle
            right: 110, // Align it towards the handle
            child: FadeInUp( // Smooth animation
              duration: Duration(seconds: 2),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7), // Semi-transparent background
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Pull the handle to\n switch between Day & Night!",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.salsa(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

          // Profile Details
          Positioned(
            top: 200,
            left: 0,
            right: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[300],
                  child: Image.asset('assets/images/profile.png', height: 100,),
                ),
                SizedBox(height: 12),
                Text(
                  userName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  userEmail,
                  style: TextStyle(fontSize: 16, ),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    AuthMethods().SignOut();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => AuthScreen()),
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Log Out"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Text Animation
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: textOpacity,
                child: Text(
                  textContent,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.salsa(
                    color: isDay ? Colors.white : Colors.amber,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}