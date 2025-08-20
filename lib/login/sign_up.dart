import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:random_string/random_string.dart';
import 'package:ternol_paints/login/database.dart';
import 'package:ternol_paints/login/login_page.dart';
import 'package:ternol_paints/login/shared_pref.dart';
import 'package:ternol_paints/screens/home/home.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  String email = "", name = "", password = "";
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  DatabaseMethods databaseMethods = DatabaseMethods();
  SharedPreferenceHelper sharedPreferenceHelper = SharedPreferenceHelper();

  registration() async {
    if (_formKey.currentState!.validate()) {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: AppTheme.white,
          content: Text("Registered Successfully", style: TextStyle(fontSize: 20.0)),
        ));

        String id = randomAlphaNumeric(15);
        Map<String, dynamic> addUserInfo = {
          "Name": nameController.text,
          "Email": emailController.text,
          "Id": id,
        };
        await databaseMethods.addUserDetail(addUserInfo, id);
        await sharedPreferenceHelper.saveUserName(nameController.text);
        await sharedPreferenceHelper.saveUserEmail(emailController.text);
        await sharedPreferenceHelper.saveUserId(id);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      } on FirebaseException catch (e) {
        String message = "An error occurred";
        if (e.code == 'weak-password') {
          message = "Password provided is too weak";
        } else if (e.code == 'email-already-in-use') {
          message = "Account already exists";
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: AppTheme.white,
          content: Text(message, style: TextStyle(fontSize: 18.0)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            height: MediaQuery.of(context).size.height / 2.5,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.darkBlue,
                 AppTheme.darkBlue
                 // Color(0xFFff5c30),
                  //Color(0xFFe74b1a),
                ],
              ),
            ),
          ),
          // White container with rounded corners
          Container(
            margin: EdgeInsets.only(top: MediaQuery.of(context).size.height / 3),
            height: MediaQuery.of(context).size.height,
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
          // Signup form
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                  Material(
                    borderRadius: BorderRadius.circular(10),
                    elevation: 6.0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Color(0xFFccccff),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Sign up', style: TextStyle(color: AppTheme.darkBlue,fontSize: 25,fontWeight: FontWeight.bold,fontFamily: 'Poppins')),
                            SizedBox(height: 20),
                            TextFormField(
                              controller: nameController,
                              validator: (value) =>
                              value!.isEmpty ? "Please enter name" : null,
                              style: TextStyle(color: AppTheme.darkBlue),
                              decoration: InputDecoration(
                                fillColor: AppTheme.white,
                                hintText: 'Name',
                                prefixIcon: Icon(Icons.person_outline,color: AppTheme.darkBlue,),
                                hintStyle: TextStyle( color: AppTheme.darkBlue,
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',),

                              ),
                            ),
                            SizedBox(height: 20),
                            TextFormField(
                              controller: emailController,
                              validator: (value) =>
                              value!.isEmpty ? "Please enter email" : null,
                              style: TextStyle(color: AppTheme.darkBlue),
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
                            SizedBox(height: 20),
                            TextFormField(
                              controller: passwordController,
                              obscureText: true,
                              validator: (value) =>
                              value!.isEmpty ? "Please enter password" : null,
                              style: TextStyle(color: AppTheme.darkBlue),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                fillColor: AppTheme.white,
                                prefixIcon: Icon(Icons.lock_outline,color: AppTheme.darkBlue,),
                                hintStyle: TextStyle(
                                  color: AppTheme.darkBlue,
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                            SizedBox(height: 30),
                            GestureDetector(
                              onTap: () async {
                                if (_formKey.currentState!.validate()) {
                                  setState(() {
                                    email = emailController.text;
                                    name = nameController.text;
                                    password = passwordController.text;
                                  });
                                  registration();
                                }
                              },
                              child: Material(
                                borderRadius: BorderRadius.circular(20),
                                elevation: 6,
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: AppTheme.white,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Sign up',
                                      style: TextStyle(
                                        fontSize: 20,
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Loginpage()),
                      );
                    },
                    child: Text(
                      "Already have an account? Login",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
