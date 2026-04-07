import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:transitrestore/Signin&Resgisters/roleselection.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart';
import 'sign_in.dart';

// ===================== SCREEN =====================
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

// ===================== STATE =====================
class _SignUpScreenState extends State<SignUpScreen> {

  // ===================== CONTROLLERS =====================
  TextEditingController _nameTextController = TextEditingController();
  TextEditingController _emailTextController = TextEditingController();
  TextEditingController _passwordTextController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              hexStringToColor("0F2027"),
              hexStringToColor("203A43"),
              hexStringToColor("2C5364"),
            ],
          ),
        ),

        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).size.height * 0.15,
              20,
              0,
            ),

            child: Column(
              children: <Widget>[

                // ===================== LOGO =====================
                logoWidget("assets/icons/logoorig-removebg-preview.png"),

                const SizedBox(height: 20),

                // ===================== TITLE =====================
                const Text(
                  "TransitRestore",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontFamily: "Montserrat",
                  ),
                ),

                const SizedBox(height: 40),

                // ===================== NAME =====================
                reusableTextField(
                  "Enter Name",
                  Icons.person_outline,
                  false,
                  _nameTextController,
                ),

                const SizedBox(height: 20),

                // ===================== EMAIL =====================
                reusableTextField(
                  "Enter Email",
                  Icons.email_outlined,
                  false,
                  _emailTextController,
                ),

                const SizedBox(height: 20),

                // ===================== PASSWORD =====================
                reusableTextField(
                  "Enter Password",
                  Icons.lock_outline,
                  true,
                  _passwordTextController,
                ),

                const SizedBox(height: 20),

                // ===================== SIGN UP BUTTON =====================
                signInUpButton(context, false, () async {

                  // VALIDATION
                  if (_nameTextController.text.isEmpty ||
                      _emailTextController.text.isEmpty ||
                      _passwordTextController.text.isEmpty) {

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }

                  try {

                    // CREATE USER
                    UserCredential userCredential =
                    await FirebaseAuth.instance
                        .createUserWithEmailAndPassword(
                      email: _emailTextController.text.trim(),
                      password: _passwordTextController.text.trim(),
                    );

                    // SAVE TO FIRESTORE
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(userCredential.user!.uid)
                        .set({
                      'name': _nameTextController.text.trim(),
                      'email': _emailTextController.text.trim(),
                      'role': 'user',
                      'createdAt': FieldValue.serverTimestamp(),
                    });

                    // SUCCESS MESSAGE
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Account created successfully")),
                    );

                    // GO TO ROLE SELECTION
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Roleselection(),
                      ),
                    );

                  } catch (e) {

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error: $e")),
                    );
                  }
                }),

                // ===================== SIGN IN OPTION =====================
                signInOption()
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== SIGN IN OPTION =====================
  Row signInOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        const Text(
          "Already have an account? ",
          style: TextStyle(color: Colors.white70),
        ),

        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SignInPage(),
              ),
            );
          },
          child: const Text(
            "Sign In",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}