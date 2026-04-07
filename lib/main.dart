import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'User_Pages/WaitingPage.dart';
import 'User_Pages/UserProfile.dart';
import 'Signin&Resgisters/sign_in.dart';
import 'Signin&Resgisters/homscreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F2027),
        fontFamily: 'Montserrat',
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFF0F2027),
              body: Center(child: CircularProgressIndicator(color: Colors.blue)),
            );
          }
          if (snapshot.hasData) {
            return const HomScreen();
          }
          return const SignInPage();
        },
      ),
      routes: {
        '/home': (context) => const HomScreen(),
        '/pending': (context) => const WaitingPage(),
        '/profile': (context) => const UserProfile(),
      },
    );
  }
}