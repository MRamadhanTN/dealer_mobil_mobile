import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/user_model.dart';
import 'package:m_victory_auto/providers/auth_provider.dart';
import 'package:m_victory_auto/widgets/custom_widgets.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController nikController;
  late TextEditingController namaController;
  late TextEditingController emailController;
  late TextEditingController telpController;
  late TextEditingController alamatController;

  String avatarUrl = "https://avatar.iran.liara.run/public";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _initControllers(widget.user);
  }

  void _initControllers(UserModel user) {
    nikController = TextEditingController(text: user.ktp ?? "");
    namaController = TextEditingController(text: user.name ?? "");
    emailController = TextEditingController(text: user.email ?? "");
    telpController = TextEditingController(text: user.telp ?? "");
    alamatController = TextEditingController(text: user.alamat ?? "");
  }

  @override
  void dispose() {
    nikController.dispose();
    namaController.dispose();
    emailController.dispose();
    telpController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AuthProvider authProvider) async {
    setState(() => isLoading = true);

    final success = await authProvider.updateProfile(
      name: namaController.text,
      email: emailController.text,
      telp: telpController.text,
      alamat: alamatController.text,
    );

    setState(() => isLoading = false);

    if (success) {
      // refresh user dari server
      await authProvider.me();
      final refreshedUser = authProvider.user;
      if (refreshedUser != null) _initControllers(refreshedUser);

      // Tampilkan snackbar sebelum kembali
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profil berhasil diperbarui"),
          backgroundColor: Colors.green,
        ),
      );

      // Kembali ke halaman profil
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: const Color(0xFF0786e0),
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await authProvider.me(); // ini untuk refresh dari server
              final refreshedUser = authProvider.user; // ambil UserModel terbaru

              if (refreshedUser != null) {
                setState(() {
                  _initControllers(refreshedUser);
                });
              }
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Avatar
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: const EdgeInsets.all(10),
                      child: InteractiveViewer(
                        panEnabled: true,
                        minScale: 0.5,
                        maxScale: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey[300],
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(avatarUrl),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // NIK (readonly)
              CustomTextField(
                label: "Nomor Induk Kependudukan",
                icon: Icons.badge,
                controller: nikController,
                readOnly: true,
              ),
              const SizedBox(height: 16),

              // Nama
              CustomTextField(
                label: "Nama Lengkap",
                icon: Icons.person,
                controller: namaController,
              ),
              const SizedBox(height: 16),

              // Email
              CustomTextField(
                label: "Email",
                icon: Icons.email,
                controller: emailController,
              ),
              const SizedBox(height: 16),

              // Nomor Telepon
              CustomTextField(
                label: "Nomor Telepon",
                icon: Icons.phone,
                controller: telpController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Alamat
              CustomTextField(
                label: "Alamat",
                icon: Icons.home,
                controller: alamatController,
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              isLoading
                  ? const CircularProgressIndicator(color: Color(0xFF0786e0))
                  : CustomButton(
                text: "Simpan Perubahan",
                onTap: () => _saveProfile(authProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}