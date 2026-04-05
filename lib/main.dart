import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/sign_in.dart';
import 'package:transitrestore/HomePage/adminHomePage.dart';  // <-- import your SQLite admin page

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();  // you can still use Firebase for auth if needed
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TransitRestore',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Replace home with SignInPage() or Adminhomepage() for testing
      home: const SignInPage(),
      // For testing admin dashboard only:
      // home: const Adminhomepage(),
    );
  }
}