import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:m_victory_auto/providers/auth_provider.dart';
import 'package:m_victory_auto/providers/mobil_provider.dart';
import 'package:m_victory_auto/providers/order_provider.dart';
import 'package:m_victory_auto/providers/paket_provider.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import 'package:m_victory_auto/widgets/card_car.dart';
import 'package:m_victory_auto/widgets/category_car.dart';
import 'package:m_victory_auto/widgets/list_order.dart';
import 'package:m_victory_auto/widgets/section_header.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, this.username = "User"});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedPaket; // simpan kode paket terpilih

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final mobilprovider = Provider.of<MobilProvider>(context, listen: false);
    mobilprovider.loadMobil();

    final paketprovider = Provider.of<PaketProvider>(context, listen: false);
    paketprovider.loadPaket();

    final authprovider = Provider.of<AuthProvider>(context, listen: false);
    authprovider.me();

    final orderprovider = Provider.of<OrderProvider>(context, listen: false);
    orderprovider.loadOrder();
  }

  // Function untuk reload data
  Future<void> _refreshData() async {
    await _loadData();
    // setState(() {}); // Refresh UI setelah data dimuat
  }

  @override
  Widget build(BuildContext context) {
    final mobilprovider = Provider.of<MobilProvider>(context);
    final mobilapi = mobilprovider.mobil;

    final authprovider = Provider.of<AuthProvider>(context);
    final userapi = authprovider.user;

    final orderprovider = Provider.of<OrderProvider>(context);
    final orderapi = orderprovider.order;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF0786e0),
        backgroundColor: Colors.white,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === HERO SECTION ===
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0786e0), Color(0xFF4fc3f7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Selamat Datang 👋",
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),

                      Text(() {
                        final fullName = userapi?.name ?? 'User';
                        final parts = fullName.split(' ');
                        if (parts.length >= 2) {
                          return parts[1]; // ambil kata kedua, yaitu "Ramadhan"
                        } else {
                          return parts.first; // kalau cuma 1 kata, tampilkan itu saja
                        }
                      }(), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),

                      const SizedBox(height: 12),
                      const Text(
                        "Temukan mobil impianmu dengan mudah 🚗",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // === MERK MOBIL ===
                SectionHeader(
                  title: "Merk Mobil",
                  onSeeAll: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const BottomNavbar(page: 1)));
                  },
                ),
                SizedBox(
                  height: 90,
                  child: Consumer<MobilProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoadingMobil) {
                        return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),));
                      }
                      return ListView(
                        scrollDirection: Axis.horizontal,
                        children: List.generate(mobilapi.length > 5 ? 5 : mobilapi.length, (index) {
                          final mobil = mobilapi[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => BottomNavbar(page: 1, merk: index + 1)),
                              );
                            },
                            child: CategoryCar(icon: Iconsax.car, mobil: mobil),
                          );
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // === REKOMENDASI ===
                SectionHeader(
                  title: "Rekomendasi Untukmu",
                  onSeeAll: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const BottomNavbar(page: 1)));
                  },
                ),
                SizedBox(
                  height: 230,
                  child: Consumer<MobilProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoadingMobil) {
                        return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),));
                      }
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: mobilapi.length >= 5 ? 5 : mobilapi.length,
                        itemBuilder: (context, index) {
                          final mobil = mobilapi[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(context, '/mobil/${mobil.kode_mobil}');
                              },
                              child: CardCar(mobil: mobil),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // === PAKET KREDIT ===
                SectionHeader(title: "Paket Kredit"),
                const SizedBox(height: 20),
                Consumer<PaketProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoadingPaket) {
                      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),));
                    }
                    if (provider.paket.isEmpty) {
                      return const Center(child: Text("Tidak ada paket tersedia"));
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dropdown Paket
                        DropdownButtonFormField<String>(
                          value: selectedPaket,
                          decoration: InputDecoration(
                            labelText: "Paket Kredit Favorit Pelanggan",
                            filled: true,
                            fillColor: Colors.blue[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items:
                              provider.paket.asMap().entries.map((entry) {
                                final index = entry.key;
                                final paket = entry.value;
                                return DropdownMenuItem<String>(
                                  value: paket.kodePaket,
                                  child: Text("Paket ${index + 1}"),
                                );
                              }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedPaket = value;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Detail Paket
                        if (selectedPaket != null)
                          Builder(
                            builder: (context) {
                              final index = provider.paket.indexWhere((p) => p.kodePaket == selectedPaket);
                              final paket = provider.paket[index];

                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.blue[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Paket ${index + 1}",
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    Text("Uang Muka: ${paket.uangMuka}%"),
                                    Text("Jumlah Cicilan: ${paket.jumlahCicilan}x"),
                                    Text("Bunga: ${paket.bunga}%"),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // === HISTORY ===
                SectionHeader(
                  title: "History Pembelian",
                  onSeeAll: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const BottomNavbar(page: 2)));
                  },
                ),
                Consumer<OrderProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoadingOrder) {
                      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),));
                    }
                    return Column(
                      children:
                          orderapi.take(5).map((order) {
                            return ListOrder(order: order);
                          }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
