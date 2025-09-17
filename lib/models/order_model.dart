import 'cicilan_model.dart';
import 'mobil_model.dart';
import 'paket_model.dart';

class orderModel {
  final String kode_transaksi;
  final String ktp;
  final String kode_mobil;
  final String? kode_paket;
  final String type_pembayaran;
  final String total_harga;
  final String total_pembayaran;
  final String tanggal_bayar;
  final int? cicilan_belum_lunas;
  final int? total_sudah_bayar;
  final int? total_semua;
  final List<cicilanModel>? cicilan;
  final mobilModel? mobil;
  final PaketModel? paket;

  orderModel({
    required this.kode_transaksi,
    required this.ktp,
    required this.kode_mobil,
    this.kode_paket,
    required this.type_pembayaran,
    required this.total_harga,
    required this.total_pembayaran,
    required this.tanggal_bayar,
    this.cicilan_belum_lunas,
    this.total_sudah_bayar,
    this.total_semua,
    this.cicilan,
    this.mobil,
    this.paket,
  });

  factory orderModel.fromJson(Map<String, dynamic> json) {
    return orderModel(
      kode_transaksi: json['kode_transaksi'],
      kode_paket: json['kode_paket'],
      kode_mobil: json['kode_mobil'],
      ktp: json['ktp'],
      type_pembayaran: json['type_pembayaran'],
      total_harga: json['total_harga'],
      total_pembayaran: json['total_pembayaran'],
      tanggal_bayar: json['tanggal_bayar'],
      cicilan_belum_lunas: json['cicilan_belum_lunas'],
      total_sudah_bayar: json['total_sudah_bayar'],
      total_semua: json['total_semua'],
      cicilan:
          json['cicilan'] != null
              ? List<cicilanModel>.from(json['cicilan'].map((x) => cicilanModel.fromJson(x)))
              : null,
      mobil: json['mobil'] != null ? mobilModel.fromJson(json['mobil']) : null,
      paket: json['paket_kredit'] != null ? PaketModel.fromJson(json['paket_kredit']) : null,
    );
  }
}
