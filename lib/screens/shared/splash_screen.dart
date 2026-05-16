import 'package:flutter/material.dart';
import 'home_screen.dart'; // Make sure this path is correct based on where you saved home_screen.dart

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFD7F1F7);
    const textColor = Color(0xFF5E5E5E);

    return Scaffold(
      backgroundColor: bgColor,
      body: InkWell(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const HomeScreen(), // Pinalitan ng HomeScreen
            ),
          );
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              children: [
                const Spacer(flex: 2),

                /// LOGO
                Center(
                  child: Image.asset(
                    'assets/images/LIVEIN_LOGO.png',
                    width: 210,
                    height: 210,
                    fit: BoxFit.contain,
                  ),
                ),

                const Spacer(flex: 3),

                /// TAP ANYWHERE
                Column(
                  children: [
                    const Text(
                      'Tap anywhere',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 130,
                      height: 1.2,
                      color: Colors.black54,
                    ),
                  ],
                ),

                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
