class PaketModel {
  final String kodePaket;
  final String uangMuka;
  final String jumlahCicilan;
  final String bunga;
  final String createdAt;
  final String updatedAt;

  PaketModel({
    required this.kodePaket,
    required this.uangMuka,
    required this.jumlahCicilan,
    required this.bunga,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaketModel.fromJson(Map<String, dynamic> json) {
    return PaketModel(
      kodePaket: json['kode_paket'] ?? '',
      uangMuka: json['uang_muka'] ?? '',
      jumlahCicilan: json['jumlah_cicilan'] ?? '',
      bunga: json['bunga'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_paket': kodePaket,
      'uang_muka': uangMuka,
      'jumlah_cicilan': jumlahCicilan,
      'bunga': bunga,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}