import 'package:flutter/material.dart';
import 'package:dropxpress/service/widget_support.dart';
import 'login.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        margin: const EdgeInsets.only(top: 20.0),
        child: Column(
          children: [
            Image.asset("images/onboard.png"),
            const SizedBox(height: 50.0),
            Text(
              "Track your parcel\n from anywhere",
              textAlign: TextAlign.center,
              style: AppWidget.HeadlineTextfeildstyle(25.0),
            ),
            const SizedBox(height: 20.0),
            Text(
              "Check the progress of your deliveries",
              textAlign: TextAlign.center,
              style: AppWidget.SimpleTextfeildstyle(16.0),
            ),
            const SizedBox(height: 30.0),
            InkWell(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LogIn()),
                );
              },
              child: Material(
                elevation: 5.0,
                borderRadius: BorderRadius.circular(40.0),
                child: Container(
                  width: MediaQuery.of(context).size.width / 1.6,
                  height: 55,
                  decoration: BoxDecoration(
                    color: const Color(0xfff8ae39),
                    borderRadius: BorderRadius.circular(40.0),
                  ),
                  child: Center(
                    child: Text(
                      "Track Now",
                      style: AppWidget.WhiteTextfeildstyle(21.0),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
