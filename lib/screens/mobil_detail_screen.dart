import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/paket_model.dart';
import 'package:m_victory_auto/models/requests/order_request.dart';
import 'package:m_victory_auto/providers/mobil_provider.dart';
import 'package:m_victory_auto/providers/paket_provider.dart';
import 'package:m_victory_auto/utils/formatter.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class MobilDetailScreen extends StatefulWidget {
  final String kode;
  const MobilDetailScreen({super.key, required this.kode});

  @override
  State<MobilDetailScreen> createState() => _MobilDetailScreenState();
}

class _MobilDetailScreenState extends State<MobilDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  // Function untuk memuat data
  Future<void> _loadData() async {
    final mobilProvider = Provider.of<MobilProvider>(context, listen: false);
    final paketProvider = Provider.of<PaketProvider>(context, listen: false);
    await mobilProvider.loadShowMobil(widget.kode);
    await paketProvider.loadPaket();
  }

  // Function untuk reload data
  Future<void> _refreshData() async {
    await _loadData();
    setState(() {}); // Refresh UI setelah data dimuat
  }

  void _showPaketPopup(BuildContext context, List<PaketModel> paketList, MobilProvider mobilProvider) {
    int? selectedIndex;
    String? localSelectedPackage;
    int dp = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.4,
              maxChildSize: 0.85,
              expand: false,
              builder: (context, scrollController) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      children: [
                        Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Pilih Paket Kredit',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ...paketList.asMap().entries.map((entry) {
                          final index = entry.key;
                          final paket = entry.value;
                          final isSelected = localSelectedPackage == paket.kodePaket;
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                localSelectedPackage = paket.kodePaket;
                                selectedIndex = index;
                                dp = (int.parse(mobilProvider.mobilShow?.harga ?? '0') *
                                    int.parse(paket.uangMuka) /
                                    100)
                                    .toInt();
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                              decoration: BoxDecoration(
                                color: isSelected ? Color(0xFF0786e0).withOpacity(0.1) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? Color(0xFF0786e0) : Colors.grey[300]!,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                '${paket.kodePaket} - ${paket.jumlahCicilan} bulan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? Color(0xFF0786e0) : Colors.black87,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total DP :", style: TextStyle(fontSize: 14, color: Colors.black54)),
                            Text(
                              CurrencyFormat.convertToIdr(dp, 0),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (selectedIndex != null) {
                                final request = OrderRequest(
                                  kode_mobil: mobilProvider.mobilShow?.kode_mobil ?? '',
                                  type_pembayaran: 'kredit',
                                  kode_paket: paketList[selectedIndex!].kodePaket,
                                );
                                await mobilProvider.orderMobil(request);
                                if (mobilProvider.isSuccessOrder) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                     SnackBar(
                                        content: Text(
                                          "Pembelian Berhasil",
                                        ),
                                        backgroundColor: const Color(0xFF0786e0),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );

                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (context) => BottomNavbar(page: 2)),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Pembelian Gagal",
                                      ),
                                      backgroundColor: Colors.redAccent[300],
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Harap pilih paket terlebih dahulu",
                                    ),
                                    backgroundColor: Colors.amber,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF0786e0),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("Cicil Sekarang", style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobilProvider = Provider.of<MobilProvider>(context);
    final mobil = mobilProvider.mobilShow;

    final paketProvider = Provider.of<PaketProvider>(context);
    final paketList = paketProvider.paket;

    return Scaffold(
      appBar: AppBar(
        title: Text(mobil?.type ?? "Detail Mobil"),
        backgroundColor: Color(0xFF0786e0),
        elevation: 0,
        foregroundColor: Colors.white, // Text AppBar jadi putih
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF0786e0),
        backgroundColor: Colors.white,
        child: mobilProvider.isLoadingMobilShow
            ? const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),
            ))
            : SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100), // beri ruang agar tombol tidak menutupi konten
          child: Column(
            children: [
              // Gambar mobil
              Container(
                margin: const EdgeInsets.all(16),
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(mobil?.gambar_url ?? ''),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              // Info mobil
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mobil?.type ?? '', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormat.convertToIdr(int.parse(mobil?.harga ?? '0'), 0),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoTile("Merk", mobil?.merk ?? ''),
                        _infoTile("Warna", mobil?.warna ?? ''),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Deskripsi",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: 200, // tinggi maksimal area deskripsi
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          mobil?.description ?? '-',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, // supaya column tidak mengambil seluruh tinggi
          children: [
            // Tombol Hubungi Dealer full width
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final phone = '62895380013428'; // format internasional +62
                  final message = Uri.encodeComponent("Halo, saya ingin menanyakan tentang mobil ${mobil?.type ?? ''}");
                  final whatsappUrl = Uri.parse("https://wa.me/$phone?text=$message");

                  if (await canLaunchUrl(whatsappUrl)) {
                    await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Tidak dapat membuka WhatsApp",
                        ),
                        backgroundColor: Colors.redAccent[300],
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.message, color: Colors.white),
                label: const Text(
                  "Hubungi Dealer via WA",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // hijau WA
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12), // jarak ke tombol beli
            // Row tombol Beli Sekarang dan Beli Kredit
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0786e0), Color(0xFF4fc3f7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        final request = OrderRequest(
                          kode_mobil: mobil?.kode_mobil ?? '',
                          type_pembayaran: 'cash',
                        );
                        await mobilProvider.orderMobil(request);
                        if (mobilProvider.isSuccessOrder) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Pembelian Berhasil",
                              ),
                              backgroundColor: Color(0xFF0786e0),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => BottomNavbar(page: 2)),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Pembelian Gagal",
                              ),
                              backgroundColor: Colors.redAccent[300],
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Beli Sekarang",
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0786e0), Color(0xFF4fc3f7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        _showPaketPopup(context, paketList, mobilProvider);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Beli Kredit",
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
