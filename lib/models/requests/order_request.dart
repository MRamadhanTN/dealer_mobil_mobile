class OrderRequest {
  final String kode_mobil;
  final String? kode_paket;
  final String type_pembayaran;

  OrderRequest({required this.kode_mobil, this.kode_paket, required this.type_pembayaran});

  // Mengubah menjadi Map untuk dikirimkan sebagai payload ke API
  Map<String, dynamic> toJson() {
    return {'kode_mobil': kode_mobil, 'type_pembayaran': type_pembayaran, 'kode_paket': kode_paket};
  }
}
