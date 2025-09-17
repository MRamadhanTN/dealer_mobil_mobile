class UserModel {
  final String? ktp;
  final String? email;
  final String? name;
  final String? alamat;
  final String? telp;
  final String? token;
  final String? verifiedAt;

  UserModel({
    required this.name,
    required this.token,
    required this.email,
    required this.alamat,
    required this.telp,
    required this.ktp,
    this.verifiedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      ktp: json['ktp'],
      name: json['nama'],
      alamat: json['alamat'],
      email: json['email'],
      token: json['token'],
      telp: json['telp'],
      verifiedAt: json['verified_at'],
    );
  }
}
