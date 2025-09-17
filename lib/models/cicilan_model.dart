class cicilanModel {
  final String kode_cicilan;
  final String kode_transaksi;
  final String status_cicilan;
  final String jatuh_tempo;
  final String total_bayar;
  final String cicilan_ke;

  cicilanModel({
    required this.kode_transaksi,
    required this.kode_cicilan,
    required this.status_cicilan,
    required this.cicilan_ke,
    required this.jatuh_tempo,
    required this.total_bayar,
  });

  factory cicilanModel.fromJson(Map<String, dynamic> json) {
    return cicilanModel(
      kode_transaksi: json['kode_transaksi'],
      kode_cicilan: json['kode_cicilan'],
      status_cicilan: json['status_cicilan'],
      cicilan_ke: json['cicilan_ke'],
      jatuh_tempo: json['jatuh_tempo'],
      total_bayar: json['total_bayar'],
    );
  }
}
