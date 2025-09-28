import 'package:aagaah_admin/mainnavigation.dart';
import 'package:aagaah_admin/mainscreens/auth/login.dart';
import 'package:aagaah_admin/mainscreens/navigationscreens/home.dart';
import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return IntroductionScreen(
      globalBackgroundColor: Colors.white,
      pages: [
        PageViewModel(
          titleWidget: Column(
            children: [
              Column(
                children: [
                  Image.asset(
                    "assets/images/logo.png", 
                    height: screenHeight * 0.08,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/1.png", 
                height: screenHeight * 0.35,
              ),
              const SizedBox(height: 30),
              const Text(
                "Stay Alert. Stay Safe.",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: Column(
            children: [
              Column(
                children: [
                  Image.asset(
                    "assets/images/logo.png", 
                    height: screenHeight * 0.08,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/2.png", 
                height: screenHeight * 0.35,
              ),
              const SizedBox(height: 30),
              const Text(
                "Every hand counts in disaster relief.",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        PageViewModel(
          titleWidget: Column(
            children: [
              Column(
                children: [
                  Image.asset(
                    "assets/images/logo.png", 
                    height: screenHeight * 0.08,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/3.png", 
                height: screenHeight * 0.35,
              ),
              const SizedBox(height: 30),
              const Text(
                "Help is just a tap away",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
      onDone: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      },
      showSkipButton: true,
      skip: const Text(
        "Skip",
        style: TextStyle(color: Colors.black),
      ),
      next: const Icon(Icons.arrow_forward),
      done: const Text(
        "Done",
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      dotsDecorator: const DotsDecorator(
        activeColor: Colors.blue,
        size: Size(10, 10),
        activeSize: Size(22, 10),
      ),
    );
  }
}
