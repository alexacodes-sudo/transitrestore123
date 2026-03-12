import 'package:flutter/material.dart';

//This part i can call any functions here wherever i can use it again

//Logo
Image logoWidget(String imageName){
  return Image.asset(
    imageName, fit: BoxFit.fitWidth,
    width: 270,
    height: 270,
    color: Colors.white,);
}

//Text Field
TextField reusableTextField(String text, IconData icon, bool isPasswordType,
  TextEditingController controller) {
  return TextField(
    controller: controller,
    obscureText: isPasswordType,
    enableSuggestions: !isPasswordType,
    autocorrect: !isPasswordType,
    cursorColor: Colors.white,
    style: TextStyle(color: Colors.white.withOpacity(0.1)),
    decoration: InputDecoration(
      prefixIcon: Icon(icon,
      color: Colors.white70,
      ),
      labelText: text,
      labelStyle: TextStyle(color: Colors.white70),
      filled: true,
        fillColor: Color(0xFF1B2A38),
      floatingLabelBehavior: FloatingLabelBehavior.never,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30.0),
        borderSide: const BorderSide(width: 0, style: BorderStyle.none)
      )
    ),
    keyboardType: isPasswordType
    ? TextInputType.visiblePassword
    : TextInputType.emailAddress,
  );
}

//Sign In Sign Up Button
Container signInUpButton(
    BuildContext context,
    bool isLogin,
    Function onTap,
    ) {
  return Container(
    width: MediaQuery.of(context).size.width,
    height: 50,
    margin: const EdgeInsets.fromLTRB(0, 10, 0, 20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(90),
    ),
    child: ElevatedButton(
      onPressed: () {
        onTap();
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
              (states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.black26;
            }
            return Colors.white;
          },
        ),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
      child: Text(
        isLogin ? 'LOG IN' : 'SIGN UP',
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ),
  );
}