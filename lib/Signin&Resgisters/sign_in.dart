import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/registration.dart';
import '../color/colors.dart';
import 'package:transitrestore/reusable_fuctions.dart';
import 'package:transitrestore/User_Pages/UserReport.dart';
import 'package:transitrestore/HomePage/adminHomePage.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  TextEditingController _passwordController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _adminCodeController = TextEditingController();

  String selectedRole = "user";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(

        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,

        decoration: BoxDecoration(
          gradient: LinearGradient(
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
              MediaQuery.of(context).size.height * 0.1,
              20,
              0,
            ),
            child: Column(
              children: [

                logoWidget("assets/icons/logoorig-removebg-preview.png"),

                const SizedBox(height: 20),

                const Text(
                  "TransitRestore",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                // ROLE
                DropdownButton<String>(
                  value: selectedRole,
                  dropdownColor: Colors.black,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: "user", child: Text("User")),
                    DropdownMenuItem(value: "admin", child: Text("Admin")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedRole = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),

                if (selectedRole == "admin")
                  reusableTextField(
                    "Admin Code",
                    Icons.security,
                    true,
                    _adminCodeController,
                  ),

                if (selectedRole == "admin")
                  const SizedBox(height: 20),

                reusableTextField(
                  "Email",
                  Icons.email,
                  false,
                  _emailController,
                ),

                const SizedBox(height: 20),

                reusableTextField(
                  "Password",
                  Icons.lock,
                  true,
                  _passwordController,
                ),

                const SizedBox(height: 20),

                // LOGIN BUTTON
                signInUpButton(context, true, () async {

                  // ================= ADMIN LOGIN =================
                  if (selectedRole == "admin") {

                    if (_adminCodeController.text != "TRNSB") {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Wrong Admin Code")),
                      );
                      return;
                    }

                    try {
                      await FirebaseAuth.instance
                          .signInWithEmailAndPassword(
                        email: _emailController.text.trim(),
                        password: _passwordController.text.trim(),
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Adminhomepage(),
                        ),
                      );

                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Login Error: $e")),
                      );
                    }

                    return;
                  }

                  // ================= USER LOGIN =================
                  try {
                    await FirebaseAuth.instance
                        .signInWithEmailAndPassword(
                      email: _emailController.text.trim(),
                      password: _passwordController.text.trim(),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                    );

                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Login Error: $e")),
                    );
                  }
                }),

                const SizedBox(height: 20),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SignUpScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    "Don't have account? Sign Up",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}