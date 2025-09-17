import 'package:flutter/material.dart';
import 'package:m_victory_auto/providers/order_provider.dart';
import 'package:m_victory_auto/utils/formatter.dart';
import 'package:provider/provider.dart';

import '../models/cicilan_model.dart';

class OrderDetailScreen extends StatefulWidget {
  final String kode;
  const OrderDetailScreen({super.key, required this.kode});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<OrderProvider>(context, listen: false);
    await provider.loadShowOrder(widget.kode);
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final order = orderProvider.orderShow;

    return Scaffold(
      appBar: AppBar(
        title: Text(order?.kode_transaksi ?? "Detail Pesanan"),
        backgroundColor: const Color(0xFF0786e0),
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF0786e0),
        child: orderProvider.isLoadingOrderShow
            ? const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              // Gambar mobil
              Container(
                margin: const EdgeInsets.all(16),
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(order?.mobil?.gambar_url ?? ''),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
              ),

              // Info utama
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.mobil?.type ?? '',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormat.convertToIdr(
                        int.tryParse(order?.total_harga ?? '0') ?? 0,
                        0,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0786e0),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Info grid
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoTile("Merk", order?.mobil?.merk ?? '-'),
                        _infoTile("Warna", order?.mobil?.warna ?? '-'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoTile("Pembayaran", (order?.type_pembayaran ?? '').toUpperCase()),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _infoTile("Tanggal Pembelian", order?.tanggal_bayar ?? '-'),

                    const SizedBox(height: 24),
                    if (order?.type_pembayaran.toLowerCase() == 'kredit')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Detail Cicilan",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _infoTile(
                                "Total bayar ${order?.paket?.jumlahCicilan} bulan :",
                                CurrencyFormat.convertToIdr(
                                  (order!.total_semua ?? 0) +
                                      (int.tryParse(order.total_pembayaran ?? "0") ?? 0),
                                  0,
                                ),
                              ),
                              _infoTile(
                                "Total DP :",
                                CurrencyFormat.convertToIdr(
                                  int.tryParse(order.total_pembayaran ?? '0') ?? 0,
                                  0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _infoTile(
                                "Sisa pembayaran :",
                                CurrencyFormat.convertToIdr(order.cicilan_belum_lunas ?? 0, 0),
                              ),
                              _infoTile(
                                "Total sudah dibayar :",
                                CurrencyFormat.convertToIdr(order.total_sudah_bayar ?? 0, 0),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 150,
                            child: Builder(
                              builder: (context) {
                                final List<cicilanModel> cicilanList = List<cicilanModel>.from(order.cicilan ?? []);

                                // Cari cicilan terbaru yang sudah lunas
                                final latestLunas = cicilanList
                                    .where((c) => c.status_cicilan == 'lunas')
                                    .toList()
                                  ..sort((a, b) => int.parse(b.cicilan_ke).compareTo(int.parse(a.cicilan_ke)));

                                cicilanModel? lastLunas;
                                if (latestLunas.isNotEmpty) {
                                  lastLunas = latestLunas.first;

                                  // Hapus cicilan ini dari list utama supaya tidak dobel
                                  cicilanList.removeWhere((c) => c.kode_cicilan == lastLunas!.kode_cicilan);
                                }

                                // Urutkan sisa cicilan → belum lunas dulu, lunas di belakang
                                cicilanList.sort((a, b) {
                                  if (a.status_cicilan != 'lunas' && b.status_cicilan == 'lunas') {
                                    return -1;
                                  } else if (a.status_cicilan == 'lunas' && b.status_cicilan != 'lunas') {
                                    return 1;
                                  }
                                  return int.parse(a.cicilan_ke).compareTo(int.parse(b.cicilan_ke));
                                });

                                // Kalau ada cicilan terakhir yang lunas → taruh paling depan
                                if (lastLunas != null) {
                                  cicilanList.insert(0, lastLunas);
                                }

                                return ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: cicilanList.length,
                                  itemBuilder: (context, index) {
                                    final cicilan = cicilanList[index];
                                    return Container(
                                      width: 220,
                                      margin: const EdgeInsets.only(right: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey.shade300),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 5,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Angsuran ke-${cicilan.cicilan_ke}",
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 7),
                                          Text("Jumlah: ${CurrencyFormat.convertToIdr(int.parse(cicilan.total_bayar), 0)}"),
                                          const SizedBox(height: 2),
                                          Text("Tanggal: ${cicilan.jatuh_tempo}"),
                                          const SizedBox(height: 2),
                                          Text(
                                            "Status: ${_getStatus(cicilan.jatuh_tempo, cicilan.status_cicilan)}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: _getTypeColor(cicilan.jatuh_tempo, cicilan.status_cicilan),
                                            ),
                                          ),
                                          const Spacer(),

                                          cicilan.status_cicilan != 'lunas'
                                              ? GestureDetector(
                                            onTap: () async {
                                              final provider = Provider.of<OrderProvider>(context, listen: false);
                                              await provider.updateCicilan(
                                                order.kode_transaksi,
                                                cicilan.kode_cicilan,
                                              );

                                              if (!mounted) return;

                                              if (provider.isUpdateSuccess) {
                                                await _refreshData();

                                                Future.delayed(Duration(milliseconds: 200), () {
                                                  if (!mounted) return;
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: const Text("Pembayaran cicilan berhasil"),
                                                      backgroundColor: const Color(0xFF0786e0),
                                                      behavior: SnackBarBehavior.floating,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                    ),
                                                  );
                                                });
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: const Text("Pembayaran cicilan gagal"),
                                                    backgroundColor: Colors.redAccent[300],
                                                    behavior: SnackBarBehavior.floating,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                              decoration: BoxDecoration(
                                                color: Colors.blue,
                                                borderRadius: BorderRadius.circular(20),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.blue.withOpacity(0.2),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: const Center(
                                                child: Text(
                                                  "Bayar",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                              : Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                            decoration: BoxDecoration(
                                              color: Colors.green.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: Colors.green, width: 1),
                                            ),
                                            child: const Center(
                                              child: Text(
                                                "LUNAS",
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.green,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Color _getTypeColor(String date, String status) {
    final now = DateTime.now();
    final splitDate = date.split("-");
    final formattedDate = DateTime(
      int.parse(splitDate[0]),
      int.parse(splitDate[1]),
      int.parse(splitDate[2]),
    );

    if (status == 'lunas') {
      return Colors.green;
    } else {
      if (now.isAfter(formattedDate) || now.isAtSameMomentAs(formattedDate)) {
        return Colors.red;
      } else {
        return Colors.grey;
      }
    }
  }

  String _getStatus(String date, String status) {
    final now = DateTime.now();
    final splitDate = date.split("-");
    final formattedDate = DateTime(
      int.parse(splitDate[0]),
      int.parse(splitDate[1]),
      int.parse(splitDate[2]),
    );

    if (status == 'lunas') {
      return 'Lunas';
    } else {
      if (now.isAfter(formattedDate) || now.isAtSameMomentAs(formattedDate)) {
        return 'Jatuh Tempo';
      } else {
        return 'Belum Lunas';
      }
    }
  }
}
