import 'package:flutter/material.dart';
import 'package:m_victory_auto/providers/auth_provider.dart';
import 'package:m_victory_auto/screens/login_screen.dart';
import 'package:m_victory_auto/screens/rule_screen.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      final mobilprovider = Provider.of<AuthProvider>(context, listen: false);
      bool isAuth = await mobilprovider.me();

      if (isAuth == true) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => BottomNavbar(page: 0)));
      } else {
        prefs.remove("token");
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
      }
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => RulesScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0786e0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Victory Auto
            Image.asset("assets/logo_favicon2.png", height: 200),
            const SizedBox(height: 20),
            const Text(
              "Victory Auto",
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
            ),
            const SizedBox(height: 10),
            const Text("Solusi Mudah Beli Mobil Impianmu", style: TextStyle(color: Colors.white70, fontSize: 20)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
