class RegisterRequest {
  final String ktp;
  final String name;
  final String email;
  final String password;
  final String confirmPassword;

  RegisterRequest({
    required this.ktp,
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  // Mengubah menjadi Map untuk dikirimkan sebagai payload ke API
  Map<String, dynamic> toJson() {
    return {'ktp': ktp, 'nama': name, 'email': email, 'password': password, 'confirm_password': confirmPassword};
  }
}
