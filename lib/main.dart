import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'Signin&Resgisters/sign_in.dart';
import 'User_Pages/UserReport.dart';
import 'User_Pages/WaitingPage.dart';
import 'User_Pages/UserProfile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // ❌ REMOVE THIS (causes issues)
  // await FirebaseAuth.instance.signOut();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TransitRestore',
      theme: ThemeData.dark(),

      home: const SignInPage(),

      routes: {
        '/home': (context) => const HomeScreen(),

        // ✅ USER REPORT PAGE
        '/pending': (context) => const WaitingPage(),

        // ✅ DELIVERY PAGE (IMPORTANT ADD)
        '/waiting': (context) => const WaitingPage(),

        '/profile': (context) => const UserProfile(),
      },
    );
  }
}