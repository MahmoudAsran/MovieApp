import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:movieapp/src/core/theme/app_color.dart';
import 'package:movieapp/src/features/onboarding/presentation/views/view_Main.dart';


class SplashScreen extends StatefulWidget {
  static const String RouteName = "splash";
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait for 3 seconds then navigate
    Timer(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Onboardingmain()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          // Logo image
          Center(
            child: Lottie.asset("assets/lottie/Movie Loading.json",height: 300),
          ),
          Text("MoviePop",style: TextStyle(
            fontSize: 35,
            fontWeight: FontWeight.bold,
            color: AppColors.yellow,
            fontStyle: FontStyle.italic
          ),),

        ],
      ),
    );
  }
}