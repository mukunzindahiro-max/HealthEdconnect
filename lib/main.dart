import 'package:flutter/material.dart';
import 'features/onboarding/screens/splash_screen.dart';

void main() {
  runApp(const HealthEdConnectApp());
}

class HealthEdConnectApp extends StatelessWidget {
  const HealthEdConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthEdConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
