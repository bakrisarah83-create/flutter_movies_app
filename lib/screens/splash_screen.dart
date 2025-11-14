// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/colors.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();


    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Stack(
        children: [

          Positioned(
            top: 280,
            left: 89,
            width: 253,
            height: 253,
            child: Image.asset(
              'assets/icons/logo.png',
              fit: BoxFit.contain,
            ),
          ),


          Positioned(
            top: 802,
            left: 125,
            width: 180,
            height: 76,
            child: Image.asset(
              'assets/icons/Mask group.png',
              fit: BoxFit.contain,
            ),
          ),


          Positioned(
            top: 872,
            left: 93,
            width: 244,
            height: 38,
            child: const Text(
              "Powered by Mohamed Emad",
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
                fontSize: 16,
                height: 38 / 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
