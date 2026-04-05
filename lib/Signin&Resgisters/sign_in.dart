import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/registration.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  TextEditingController _passwordtextcontroller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  hexStringToColor("0F2027"),
                  hexStringToColor("203A43"),
                  hexStringToColor("2C5364"),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
            child: Column(
              children: <Widget>[
                logoWidget("assets/icons/logoorig-removebg-preview.png"),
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
                reusableTextField(
                signInUpButton(context, true, () async {

                    ScaffoldMessenger.of(context).showSnackBar(
                    );
                    return;
                  }

                  try {

                    await FirebaseAuth.instance.signInWithEmailAndPassword(
                    );

                    Navigator.pushReplacement(
                      context,
                    );
                  } catch (e) {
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

  Row signUpOP(){
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
            style: TextStyle(color: Colors.white70)),
        GestureDetector(
          onTap: (){
          },
          ),
        )
      ],
    );
  }
}