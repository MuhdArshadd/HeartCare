import 'package:flutter/material.dart';
import 'package:heartcare/view/app_bar/main_navigation.dart';
import 'package:provider/provider.dart';
import 'package:heartcare/model/provider/user_provider.dart';
import 'package:heartcare/view/login_screen.dart';

class SplashScreen extends StatefulWidget {
  final bool fromNotification;
  final int? notificationId;

  const SplashScreen({
    Key? key,
    this.fromNotification = false,
    this.notificationId,
  }) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    await Future.delayed(const Duration(seconds: 3)); 

    if (!mounted) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (userProvider.user == null) {
      await userProvider.loadAuthFromPrefs();
    }

    if (userProvider.isLoggedIn) {
      // User is logged in (JWT and User profile exist)
      if (widget.fromNotification) {
        _handleNotificationRouting(context);
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen(selectedIndex: 0)),
        );
      }
    } else {
      // No valid session found, redirect to Login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  // Extracted routing logic for cleaner code
  void _handleNotificationRouting(BuildContext context) {
    int index;
    switch (widget.notificationId) {
      case 1: // Morning
      case 2: // Afternoon
      case 3: // Evening
      case 4: // Night
        index = 1; // Treatment Screen
        break;
      case 5: // Daily Health Check
        index = 0; // Home Screen
        break;
      case 6: // Family "Poke"
        index = 2; // Family Screen
        break;
      default:
        index = 0;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MainNavigationScreen(selectedIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage('assets/images/HeartCare_logo.png'),
              height: 250, 
            ),
            SizedBox(height: 20),
            Text(
              'HeartCare',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Your Smart Cardiovascular Companion',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(
              color: Colors.redAccent,
            ),
            SizedBox(height: 15),
            Text(
              'Getting everything ready for you...',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}