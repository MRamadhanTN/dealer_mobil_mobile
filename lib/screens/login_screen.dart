import 'package:flutter/material.dart';
import 'package:m_victory_auto/screens/forgot__password_screen.dart';
import 'package:m_victory_auto/screens/register_screen.dart';
import 'package:m_victory_auto/screens/verify_screen.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import '../widgets/custom_widgets.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Image.asset("assets/logo_favicon12.png", height: 200),
                  Text(
                    "Victory Auto",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0786e0),
                      fontSize: 40,
                    ),
                  ),
                  const SizedBox(height: 40),
                  CustomTextField(
                      label: "Email",
                      icon: Icons.email,
                      controller: emailController),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: "Password",
                    icon: Icons.lock,
                    controller: passwordController,
                    isPasswordField: true,
                  ),
                  const SizedBox(height: 20),
                  authProvider.isLoading
                      ? const CircularProgressIndicator(color: Color(0xFF0786e0))
                      : CustomButton(
                    text: "Login",
                    onTap: () async {
                      final email = emailController.text;
                      final password = passwordController.text;

                      await authProvider.login(email, password);

                      if (authProvider.isAuthenticated) {
                        // CEK EMAIL SUDAH VERIFIED ATAU BELUM
                        if (authProvider.user!.verifiedAt == null) {
                          // BELUM VERIFIED -> arahkan ke VerifyScreen
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => VerifyScreen()),
                          );
                        } else {
                          // SUDAH VERIFIED -> langsung ke BottomNavbar
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    BottomNavbar(page: 0)),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              authProvider.errorMessage,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: const Color(0xFF0786e0),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen()),
                          );
                        },
                        child: const Text(
                          "Lupa Password",
                          style: TextStyle(
                              color: Color(0xFF0786e0),
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          );
                        },
                        child: const Text(
                          "Belum punya akun?",
                          style: TextStyle(
                              color: Color(0xFF0786e0),
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}