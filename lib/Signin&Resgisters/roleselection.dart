import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:transitrestore/Signin&Resgisters/sign_in.dart';

class Roleselection extends StatefulWidget {
  const Roleselection({super.key});

  @override
  State<Roleselection> createState() => _RoleselectionState();
}

class _RoleselectionState extends State<Roleselection> {
  @override

  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        child: Text("Logout"),
        onPressed: () {
          FirebaseAuth.instance.signOut().then((value) {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => SignInPage()));
          });
        },
      ),
    );
  } //widget
}
