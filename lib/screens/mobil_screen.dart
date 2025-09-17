import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:m_victory_auto/providers/mobil_provider.dart';
import 'package:m_victory_auto/utils/formatter.dart';
import 'package:m_victory_auto/widgets/section_header.dart';
import 'package:provider/provider.dart';

class MobilScreen extends StatefulWidget {
  final int merk;
  const MobilScreen({super.key, required this.merk});

  @override
  State<MobilScreen> createState() => _MobilScreenState();
}

class _MobilScreenState extends State<MobilScreen> {
  String _searchQuery = "";
  String _selectedMerk = "Semua";
  int setMerk = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<MobilProvider>(context, listen: false).loadMobil();
    });

    setMerk = widget.merk != 0 ? widget.merk : 0;
  }

  Future<void> _refreshData() async {
    await Provider.of<MobilProvider>(context, listen: false).loadMobil();
  }

  @override
  Widget build(BuildContext context) {
    final mobilProvider = Provider.of<MobilProvider>(context);
    final allMobil = mobilProvider.mobil;

    // Ambil semua merk unik
    final merkList = [
      "Semua",
      ...{for (var m in allMobil) m.merk},
    ];

    _selectedMerk = merkList[setMerk] ?? 'Semua';

    // Filter mobil berdasarkan pencarian & kategori
    final filteredMobil =
        allMobil.where((m) {
          final cocokSearch =
              _searchQuery.isEmpty ||
              m.merk!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              m.type!.toLowerCase().contains(_searchQuery.toLowerCase());

          final cocokKategori = _selectedMerk == "Semua" || m.merk == _selectedMerk;

          return cocokSearch && cocokKategori;
        }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF0786e0),
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔎 Search bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Cari mobil favoritmu...",
                    prefixIcon: const Icon(Iconsax.search_normal),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                  ),
                ),
              ),

              // 🚘 Kategori Merk
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SectionHeader(title: "Merk Mobil")),
              const SizedBox(height: 12),

              SizedBox(
                height: 50,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: merkList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final merk = merkList[index];
                    final isSelected = merk == _selectedMerk;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedMerk = merk;
                          setMerk = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
                          boxShadow:
                              isSelected
                                  ? [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                  : [],
                        ),
                        child: Center(
                          child: Text(
                            merk!,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // 📋 Daftar Mobil
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(title: "Pilih mobil impian anda!"),
              ),
              const SizedBox(height: 12),
              Expanded(
                child:
                    mobilProvider.isLoadingMobil
                        ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),))
                        : filteredMobil.isEmpty
                        ? const Center(child: Text("Mobil tidak ditemukan", style: TextStyle(fontSize: 16)))
                        : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredMobil.length,
                          itemBuilder: (context, index) {
                            final mobil = filteredMobil[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, '/mobil/${mobil.kode_mobil}');
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // 📷 Gambar Mobil
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(16),
                                        bottomLeft: Radius.circular(16),
                                      ),
                                      child: Image.network(
                                        mobil?.gambar_url ?? '',
                                        width: 120,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // ℹ️ Info Mobil
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              mobil.merk!,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.blue,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              mobil.type!,
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              CurrencyFormat.convertToIdr(int.parse(mobil?.harga ?? '0'), 0),
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const Padding(
                                      padding: EdgeInsets.only(right: 12),
                                      child: Icon(Iconsax.arrow_right_3, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
