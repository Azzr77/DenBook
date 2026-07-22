import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../repositories/business_repository.dart';
import '../../../repositories/settings_repository.dart';

import '../auth/screens/login_screen.dart';
import '../setup/screens/setup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startApp();
  }

  Future<void> _startApp() async {
    await Future.delayed(const Duration(seconds: 3));

    final setupComplete = await SettingsRepository.instance.getBool(
      AppConstants.setupCompleteKey,
    );

    final businessExists =
        await BusinessRepository.instance.businessExists();

    if (!mounted) return;

    if (setupComplete == true && businessExists) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const SetupScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 240,
                height: 240,
              ),

              const SizedBox(height: 20),

              Text(
                'Customer Ledger & Debtor Management',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 35),

              const SizedBox(
                width: 250,
                child: LinearProgressIndicator(),
              ),

              const SizedBox(height: 60),

              const Divider(),

              const SizedBox(height: 10),

              const Text(
                'Powered by Azztek Office Solutions',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Contact: 0100 970 852',
              ),
            ],
          ),
        ),
      ),
    );
  }
}