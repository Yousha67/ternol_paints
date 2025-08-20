import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ternol_paints/login/forget_password.dart';
import 'package:ternol_paints/login/sign_up.dart';
import 'package:ternol_paints/screens/home/home.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  String email = "", password = "";
  TextEditingController useremailcontroller = TextEditingController();
  TextEditingController userpasswordcontroller = TextEditingController();
  final _formkey = GlobalKey<FormState>();

  userLogin() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.white,
          content: Text("Welcome back!", style: TextStyle(fontSize: 20.0)),
        ),
      );
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomePage()));
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'user-not-found') {
        message = "No user found for this email.";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password. Please try again.";
      } else if (e.code == 'invalid-email') {
        message = "The email address is not valid.";
      } else {
        message = "Error: ${e.message}";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.white,
          content: Text(message, style: TextStyle(fontSize: 18.0, color: AppTheme.darkBlue)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("An unexpected error occurred.", style: TextStyle(fontSize: 18.0, color:  AppTheme.darkBlue)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: MediaQuery.sizeOf(context).height / 2.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.darkBlue,AppTheme.darkBlue],
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: MediaQuery.sizeOf(context).height / 3),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFccccff),
                  Color(0xFFD3D3D3),
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                Material(
                  borderRadius: BorderRadius.circular(8),
                  elevation: 6.0,
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color:  Color(0xFFccccff),
                    ),
                    child: Form(
                      key: _formkey,
                      child: Column(
                        children: [
                          SizedBox(height: 20),
                          Text('Login', style: TextStyle(color: AppTheme.darkBlue,fontSize: 25,fontWeight: FontWeight.bold,fontFamily: 'Poppins')),
                          SizedBox(height: 20),
                          TextFormField(
                            controller: useremailcontroller,
                            style: TextStyle(color: AppTheme.darkBlue),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Email',
                              fillColor: AppTheme.white,
                              prefixIcon: Icon(Icons.email_outlined,color: AppTheme.darkBlue,),
                              hintStyle:TextStyle( color: AppTheme.darkBlue,
                                fontSize: 18.0,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins',),
                            ),
                          ),
                          SizedBox(height: 10),
                          TextFormField(
                            controller: userpasswordcontroller,
                            style: TextStyle(color: AppTheme.darkBlue),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'Password',
                              fillColor: AppTheme.white,
                              prefixIcon: Icon(Icons.password_outlined,color: AppTheme.darkBlue,),
                              hintStyle:TextStyle( color: AppTheme.darkBlue,
                                fontSize: 18.0,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins',),
                            ),
                          ),
                          SizedBox(height: 10),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => ForgetPassword()));
                            },
                            child: Align(
                              alignment: Alignment.topRight,
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          GestureDetector(
                            onTap: () {
                              if (_formkey.currentState!.validate()) {
                                email = useremailcontroller.text;
                                password = userpasswordcontroller.text;
                                userLogin();
                              }
                            },
                            child: Material(
                              borderRadius: BorderRadius.circular(20),
                              elevation: 6,
                              child: Container(
                                width: 150,
                                padding: EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: AppTheme.white,
                                ),
                                child: Center(
                                  child: Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkBlue,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SignUp()));
                  },
                  child: Text(
                    "Don't have an account? Sign up",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
