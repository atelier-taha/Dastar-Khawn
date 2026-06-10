import 'package:flutter/material.dart';

import 'routes.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'utils/session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DastarKhawnApp());
}

class DastarKhawnApp extends StatelessWidget {
  const DastarKhawnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dastar Khawn',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)),
        useMaterial3: true,
      ),
      home: const SplashGate(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
      routes: AppRoutes.map,
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    _decideStart();
  }

  Future<void> _decideStart() async {
    // Short splash delay (optional)
    await Future.delayed(const Duration(milliseconds: 600));

    final guest = await Session.isGuest();
    if (!mounted) return;

    if (guest) {
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } else {
      Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}