import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'login_screen.dart';

class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key});

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  bool isAgreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea( // biar tidak ketabrak status bar
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Bagian konten di tengah
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Iconsax.document_text, // bisa ganti ke Iconsax.shield_tick
                      size: 70,
                      color: Color(0xFF0786e0),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Ketentuan Penggunaan",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0786e0),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: DefaultTextStyle(
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 15.2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("1. Anda harus memiliki akun untuk membeli mobil"),
                            SizedBox(height: 10),
                            Text("2. Pembelian bisa dilakukan secara Cash maupun Kredit"),
                            SizedBox(height: 10),
                            Text("3. Data pengguna akan dijaga dengan aman"),
                            SizedBox(height: 10),
                            Text("4. Dengan melanjutkan, Anda menyetujui ketentuan"),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bagian bawah (button + checkbox)
              Column(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAgreed ? const Color(0xFF0786e0) : Colors.grey,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: isAgreed
                        ? () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                      );
                    }
                        : null,
                    child: const Text(
                      "Lanjutkan",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Row(
                    children: [
                      Checkbox(
                        value: isAgreed,
                        activeColor: const Color(0xFF0786e0),
                        onChanged: (value) {
                          setState(() {
                            isAgreed = value ?? false;
                          });
                        },
                      ),
                      const Expanded(
                        child: Text(
                          "Saya menyetujui semua ketentuan aplikasi",
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
