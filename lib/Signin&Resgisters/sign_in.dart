import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/registration.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:transitrestore/homscreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  TextEditingController _passwordtextcontroller = TextEditingController();
  TextEditingController _usernameTextController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.height,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  hexStringToColor("0F2027"),
                  hexStringToColor("203A43"),
                  hexStringToColor("2C5364"),
                ])),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).size.height * 0.2, 20, 0),
            child: Column(
              children: <Widget>[
                logoWidget("assets/icons/logoorig-removebg-preview.png"),
                SizedBox(height: 20),
                Text(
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
                SizedBox(height: 30),
                SizedBox(height: 30),
                reusableTextField(
                    "Enter Username", Icons.person_outline, false,
                    _usernameTextController),
                SizedBox(height: 20),
                reusableTextField("Enter Password", Icons.lock_outline, true,
                    _passwordtextcontroller),
                SizedBox(height: 20),
                signInUpButton(context, true, () async {

                  if (_usernameTextController.text.trim().isEmpty ||
                      _passwordtextcontroller.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill in all fields")),
                    );
                    return;
                  }

                  try {
                    QuerySnapshot query = await FirebaseFirestore.instance
                        .collection('users')
                        .where('username', isEqualTo: _usernameTextController.text.trim())
                        .get();

                    if (query.docs.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Username not found")),
                      );
                      return;
                    }

                    String email = query.docs.first['email'];

                    await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: email,
                      password: _passwordtextcontroller.text.trim(),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomScreen()),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Login failed: ${e.toString()}")),
                    );
                  }
                }),
                signUpOP()
              ],
            ),
          ),
        ),
      ),
    );
  }

  //Sign up option
  Row signUpOP(){
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Don't have acoount? ",
            style: TextStyle(color: Colors.white70)),
        GestureDetector(
          onTap: (){
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const SignUpScreen()));
          },
          child: const Text('Sign Up',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        )
      ],
    );
  }
}