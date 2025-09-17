import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/requests/register_request.dart';
import 'package:m_victory_auto/providers/auth_provider.dart';
import 'package:m_victory_auto/screens/login_screen.dart';
import 'package:m_victory_auto/screens/verify_screen.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_widgets.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  // Fungsi cek password kuat
  bool isPasswordStrong(String password) {
    final passwordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[\W_]).{8,}$');
    return passwordRegex.hasMatch(password);
  }

  @override
  Widget build(BuildContext context) {
    final ktpController = TextEditingController();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset("assets/logo_favicon12.png", height: 200),
                const Text(
                  "Daftar Akun",
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                CustomTextField(label: "Nomor Induk Kependudukan", icon: Icons.credit_card, controller: ktpController),
                const SizedBox(height: 20),
                CustomTextField(label: "Nama Lengkap", icon: Icons.person, controller: nameController),
                const SizedBox(height: 16),
                CustomTextField(label: "Email", icon: Icons.email, controller: emailController),
                const SizedBox(height: 16),
                CustomTextField(
                  label: "Password",
                  icon: Icons.lock,
                  controller: passwordController,
                  isPasswordField: true,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: "Konfirmasi Password",
                  icon: Icons.lock_outline,
                  controller: confirmPasswordController,
                  isPasswordField: true,
                ),
                const SizedBox(height: 20),
                authProvider.isLoading
                    ? const CircularProgressIndicator(
                      color: Color(0xFF0786e0), // 🔵 Loading warna biru
                    )
                    : CustomButton(
                      text: "Daftar",
                      onTap: () async {
                        // Validasi password tidak boleh kosong
                        if (passwordController.text.isEmpty || confirmPasswordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                "Password tidak boleh kosong!",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                          return;
                        }

                        // Validasi konfirmasi password
                        if (passwordController.text != confirmPasswordController.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                "Konfirmasi password tidak sama!",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: const Color(0xFF0786e0),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                          return;
                        }

                        // Validasi password kuat
                        if (!isPasswordStrong(passwordController.text)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                "Password minimal 8 karakter, harus ada huruf besar, huruf kecil, angka, dan simbol.",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              backgroundColor: Colors.red,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                          return;
                        }

                        //         final request = RegisterRequest(
                        //           ktp: ktpController.text,
                        //           name: nameController.text,
                        //           email: emailController.text,
                        //           password: passwordController.text,
                        //           confirmPassword: confirmPasswordController.text,
                        //         );
                        //         final res = await authProvider.register(request);
                        //         if (res) {
                        //           if (authProvider.user?.verifiedAt == null) {
                        //             Navigator.push(context, MaterialPageRoute(builder: (context) => BottomNavbar(page: 0)));
                        //           } else {
                        //             Navigator.push(context, MaterialPageRoute(builder: (context) => BottomNavbar(page: 0)));
                        //           }
                        //         } else {
                        //           ScaffoldMessenger.of(
                        //             context,
                        //           ).showSnackBar(SnackBar(content: Text(authProvider.errorMessage)));
                        //         }
                        //       },
                        //     ),
                        // const SizedBox(height: 20),

                        // Jika validasi lolos → lanjut daftar
                        final request = RegisterRequest(
                          ktp: ktpController.text,
                          name: nameController.text,
                          email: emailController.text,
                          password: passwordController.text,
                          confirmPassword: confirmPasswordController.text,
                        );

                        final res = await authProvider.register(request);

                        if (res) {
                          // Registrasi sukses → cek apakah user sudah terverifikasi
                          if (authProvider.user?.verifiedAt == null) {
                            // Arahkan ke halaman OTP
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => VerifyScreen()),
                            );
                          } else {
                            // Jika sudah verified, langsung ke home
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => BottomNavbar(page: 0)),
                            );
                          }
                        } else {
                          // Registrasi gagal → tampilkan error
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(authProvider.errorMessage),
                              backgroundColor: const Color(0xFF0786e0),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                    ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context); // kembali ke login
                  },
                  child: const Text(
                    "Sudah punya akun? Masuk",
                    style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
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
