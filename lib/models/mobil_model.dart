class mobilModel {
  final String? kode_mobil;
  final String? merk;
  final String? type;
  final String? warna;
  final String? harga;
  final String? gambar_url;
  final String? description;

  mobilModel({
    this.kode_mobil,
    this.merk,
    this.type,
    this.warna,
    this.harga,
    this.gambar_url,
    this.description,
  });

  factory mobilModel.fromJson(Map<String, dynamic> json) {
    return mobilModel(
      kode_mobil: json['kode_mobil'],
      merk: json['merk'],
      type: json['type'],
      warna: json['warna'],
      harga: json['harga'],
      gambar_url: json['gambar_url'],
      description: json['description'],
    );
  }


  factory mobilModel.addTypeFromJson(Map<String, dynamic> json) {
    return mobilModel(
      type: json['type'],
    );
  }

  @override
  String toString() {
    return 'mobilModel(kode_mobil: $kode_mobil, merk: $merk, type: $type, warna: $warna, harga: $harga, gambar_url: $gambar_url, description: $description)';
  }
}