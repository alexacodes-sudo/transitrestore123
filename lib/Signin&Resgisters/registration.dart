import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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

  // ===================== CONTROLLERS (INPUT HANDLERS) =====================
  TextEditingController _nameTextController = TextEditingController();
  TextEditingController _emailTextController = TextEditingController();
  TextEditingController _passwordTextController = TextEditingController();

  @override
  // ===================== MAIN UI BUILD =====================
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== PAGE BODY =====================
      body: Container(

        // ===================== DEVICE SCREEN SIZE =====================
        width: MediaQuery.of(context).size.height,
        height: MediaQuery.of(context).size.height,

        // ===================== BACKGROUND DESIGN =====================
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

        // ===================== SCROLLABLE CONTENT =====================
        child: SingleChildScrollView(
          child: Padding(

            // ===================== PAGE PADDING =====================
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).size.height * 0.15,
              20,
              0,
            ),

            // ===================== MAIN COLUMN =====================
            child: Column(
              children: <Widget>[

                // ===================== LOGO =====================
                logoWidget("assets/icons/logoorig-removebg-preview.png"),

                const SizedBox(height: 20),

                // ===================== APP TITLE =====================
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

                // ===================== NAME INPUT =====================
                reusableTextField(
                  "Enter Name",
                  Icons.person_outline,
                  false,
                  _nameTextController,
                ),

                const SizedBox(height: 20),

                // ===================== EMAIL INPUT =====================
                reusableTextField(
                  "Enter Email",
                  Icons.email_outlined,
                  false,
                  _emailTextController,
                ),

                const SizedBox(height: 20),

                // ===================== PASSWORD INPUT =====================
                reusableTextField(
                  "Enter Password",
                  Icons.lock_outline,
                  true,
                  _passwordTextController,
                ),

                const SizedBox(height: 20),

                // ===================== SIGN UP BUTTON =====================
                signInUpButton(context, false, () {

                  // ===================== FIREBASE SIGN UP =====================
                  FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                    email: _emailTextController.text,
                    password: _passwordTextController.text,
                  )

                  // ===================== SUCCESS =====================
                      .then((value) {
                    print("Created New Account");

                    // NAVIGATE TO ROLE SELECTION
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => Roleselection()),
                    );
                  })

                  // ===================== ERROR HANDLING =====================
                      .onError((error, stackTrace) {
                    print("Error ${error.toString()}");
                  });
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

  // ===================== SIGN IN ROW =====================
  Row signInOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        // TEXT PROMPT
        const Text(
          "Already have an account? ",
          style: TextStyle(color: Colors.white70),
        ),

        // CLICKABLE SIGN IN
        GestureDetector(
          onTap: () {

            // NAVIGATE TO SIGN IN PAGE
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