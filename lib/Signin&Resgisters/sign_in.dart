import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/registration.dart';
import 'package:transitrestore/User_Pages/UserReport.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart';
import 'package:transitrestore/HomePage/UserHomePage.dart'; // user home
import 'package:transitrestore/HomePage/adminHomePage.dart'; // admin

// ===================== SCREEN =====================
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

// ===================== STATE =====================
class _SignInPageState extends State<SignInPage> {

  // ===================== CONTROLLERS (INPUT HANDLERS) =====================
  TextEditingController _passwordtextcontroller = TextEditingController();
  TextEditingController _emailTextController = TextEditingController();
  TextEditingController _adminCodeController = TextEditingController();

  // ===================== ROLE STATE =====================
  String selectedRole = "user"; // default role

  @override
  // ===================== MAIN UI BUILD =====================
  Widget build(BuildContext context) {
    return Scaffold(

      // ===================== PAGE BODY =====================
      body: Container(

        // ===================== DEVICE SCREEN SIZE =====================
        width: MediaQuery.of(context).size.width,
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
              MediaQuery.of(context).size.height * 0.1, // top spacing
              20,
              0,
            ),

            // ===================== MAIN COLUMN =====================
            child: Column(
              children: <Widget>[

                // ===================== LOGO =====================
                logoWidget("assets/icons/logoorig-removebg-preview.png"),

                const SizedBox(height: 10), //SPACE

                // ===================== APP TITLE =====================
                const Text(
                  "TransitRestore",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontFamily: "Montserrat",
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 25),

                // ===================== ROLE SELECTION DROPDOWN =====================
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButton<String>(
                    value: selectedRole,
                    dropdownColor: Colors.black87,
                    isExpanded: true,
                    underline: const SizedBox(),
                    style: const TextStyle(color: Colors.white),

                    // ===================== ROLE OPTIONS =====================
                    items: const [
                      DropdownMenuItem(value: "user", child: Text("User")),
                      DropdownMenuItem(value: "admin", child: Text("Admin")),
                    ],

                    // ===================== ROLE CHANGE LOGIC =====================
                    onChanged: (value) { //EVENT LISTENER CHANGE VALUE
                      setState(() {
                        selectedRole = value!; //NOT NULL VALUE
                      });
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // ===================== ADMIN CODE FIELD (CONDITIONAL) =====================
                if (selectedRole == "admin")
                  reusableTextField(
                    "Enter Admin Code",
                    Icons.security,
                    true,
                    _adminCodeController,
                  ),

                if (selectedRole == "admin")
                  const SizedBox(height: 20),

                // ===================== EMAIL INPUT =====================
                reusableTextField(
                  "Enter Email",
                  Icons.person_outline,
                  false,
                  _emailTextController,
                ),

                const SizedBox(height: 20),

                // ===================== PASSWORD INPUT =====================
                reusableTextField(
                  "Enter Password",
                  Icons.lock_outline,
                  true,
                  _passwordtextcontroller,
                ),

                const SizedBox(height: 20),

                // ===================== LOGIN BUTTON =====================
                signInUpButton(context, true, () async {

                  // ===================== ADMIN LOGIN LOGIC =====================
                  if (selectedRole == "admin") {

                    // CHECK ADMIN CODE
                    if (_adminCodeController.text == "TRNSB") {

                      // NAVIGATE TO ADMIN HOME
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Adminhomepage(),
                        ),
                      );

                    } else {

                      // SHOW ERROR MESSAGE
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Wrong Admin Code")),
                      );
                    }

                    return;
                  }

                // ===================== USER LOGIN (FIREBASE AUTH) =====================
                  try {

                    // AUTHENTICATE USER
                    await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: _emailTextController.text,
                      password: _passwordtextcontroller.text,
                    );

                    // NAVIGATE TO USER HOME
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                    );

                  } catch (e) {

                    // HANDLE LOGIN ERROR
                    print("Login Error: $e");
                  }
                }),

                // ===================== SIGN UP OPTION =====================
                signUpOP()
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== SIGN UP ROW =====================
  Row signUpOP() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        // TEXT PROMPT
        const Text("Don't have account? ",
            style: TextStyle(color: Colors.white70)),

        // CLICKABLE SIGN UP
        GestureDetector(
          onTap: () {

            // NAVIGATE TO SIGN UP PAGE
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SignUpScreen()),
            );
          },
          child: const Text(
            ' Sign Up',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        )
      ],
    );
  }
}