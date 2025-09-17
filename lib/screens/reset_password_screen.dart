import 'package:flutter/material.dart';
import '../widgets/custom_widgets.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final otpController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset("assets/logo_favicon12.png", height: 200),
                const Text(
                  "Reset Password",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0786e0),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                const Text(
                  "Masukkan kode OTP yang dikirimkan melalui WhatsApp\n"
                      "dan buat password baru Anda.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 30),

                // Input OTP
                CustomTextField(
                  label: "Kode OTP",
                  icon: Icons.lock_clock,
                  controller: otpController,
                ),
                const SizedBox(height: 16),

                // Input Password Baru
                CustomTextField(
                  label: "Password Baru",
                  icon: Icons.lock,
                  controller: passwordController,
                  isPasswordField: true,
                ),
                const SizedBox(height: 16),

                // Konfirmasi Password
                CustomTextField(
                  label: "Konfirmasi Password",
                  icon: Icons.lock_outline,
                  controller: confirmPasswordController,
                  isPasswordField: true,
                ),
                const SizedBox(height: 24),

                // Tombol Simpan Password
                CustomButton(
                  text: "Simpan Password",
                  onTap: () {
                    if (passwordController.text != confirmPasswordController.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Password dan Konfirmasi Password tidak sama!"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // TODO: Kirim ke backend untuk validasi OTP + update password

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Link kembali ke login
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    "← Kembali ke Login",
                    style: TextStyle(
                      color: Color(0xFF0786e0),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
