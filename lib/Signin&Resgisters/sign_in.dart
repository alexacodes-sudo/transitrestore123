import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/registration.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart'; //call reusable tools

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  TextEditingController _passwordtextcontroller = TextEditingController();
  TextEditingController _emailTextController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery
            .of(context)
            .size
            .height,
        height: MediaQuery
            .of(context)
            .size
            .height,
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
          child: Padding(padding: EdgeInsets.fromLTRB(
              20, MediaQuery
              .of(context)
              .size
              .height * 0.2, 20, 0),
              child: Column(
                children: <Widget>[
                  logoWidget("assets/icons/logoorig-removebg-preview.png"),
                  SizedBox(height: 20),
                  // spacing between logo and text
                  Text(
                    "TransitRestore",
                    style: TextStyle(
                      color: Colors.white,
                      // white text for dark background
                      fontSize: 32,
                      // size of the app name
                      fontWeight: FontWeight.bold,
                      // bold for emphasis
                      letterSpacing: 1.5,
                      // optional spacing between letters
                      fontFamily: "Montserrat", // modern font (ensure added in pubspec.yaml)
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  // spacing between app name and username field
                  SizedBox(
                    height: 30,
                  ),
                  reusableTextField(
                      "Enter Username", Icons.person_outline, false,
                      _emailTextController),
                  SizedBox(
                    height: 20,
                  ),
                  reusableTextField("Enter Password", Icons.lock_outline, true,
                      _passwordtextcontroller),
                  SizedBox(
                    height: 20,
                  ),
                  signInUpButton(context, true, () {}),
                  signUpOP()
                ],)),),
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
              MaterialPageRoute(builder: (context) => SignUpScreen()));
            },
            child: const Text('Sign Up',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        ],
      );
    }
  }