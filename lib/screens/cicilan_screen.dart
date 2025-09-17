import 'dart:io';

import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/mobil_model.dart';
import 'package:m_victory_auto/providers/paket_provider.dart';
import 'package:provider/provider.dart';

class CicilanScreen extends StatefulWidget {
  final mobilModel? mobil;
  const CicilanScreen({super.key, required this.mobil});

  @override
  State<CicilanScreen> createState() => _CicilanScreenState();
}

class _CicilanScreenState extends State<CicilanScreen> {
  @override
  void initState() {
    super.initState();

    loadData();
  }

  Future<void> loadData() async {
    final paketprovider = Provider.of<PaketProvider>(context, listen: false);
    paketprovider.loadPaket();
  }

  Widget build(BuildContext context) {
    String? localSelectedPackage;
    final mobil = widget.mobil;

    final paketProvider = Provider.of<PaketProvider>(context);
    final paketapi = paketProvider.paket;

    return Scaffold(
      // backgroundColor: const Color(0xFFccffd5),
      appBar: AppBar(
        title: Text(mobil?.type ?? 'Loading...'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Informasi List Paket
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Consumer<PaketProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoadingPaket) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (paketapi.isEmpty) {
                    return Center(child: Text("tidak ada paket cicilan yang cocok"));
                  }
                  return Column(
                    children:
                        paketapi
                            .asMap()
                            .map((index, paket) {
                              final isSelected = localSelectedPackage == paket.kodePaket;
                              return MapEntry(
                                index,
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      localSelectedPackage = paket.kodePaket;
                                    });
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 5.0),
                                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? Colors.blue[50]
                                              : Colors.grey[200], // Warna latar belakang saat dipilih
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            isSelected ? Colors.blue : Colors.grey[200]!, // Warna border saat dipilih
                                        width: 2,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          paket.kodePaket + ", ${paket.jumlahCicilan} bulan, bunga ${paket.bunga}",
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            })
                            .values
                            .toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Beli Sekarang
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // Tombol kedua dengan Expanded agar tombol mengambil ruang secara proporsional
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        //
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF86a8ff),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Beli Kredit',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
