import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:m_victory_auto/providers/order_provider.dart';
import 'package:m_victory_auto/utils/formatter.dart';
import 'package:m_victory_auto/widgets/section_header.dart';
import 'package:provider/provider.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _searchQuery = "";
  String _selectedType = "Semua";
  final TextEditingController _searchController = TextEditingController();
  final RefreshIndicatorState _refreshIndicator = RefreshIndicatorState();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).loadOrder();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Function untuk reload data
  Future<void> _refreshData() async {
    await Provider.of<OrderProvider>(context, listen: false).loadOrder();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final allOrders = orderProvider.order;

    // Tipe pembayaran yang tersedia
    final typeSet = <String>{"Semua"};
    for (var order in allOrders) {
      typeSet.add(order.type_pembayaran);
    }
    final typeList = typeSet.toList();

    // Filter order berdasarkan pencarian & tipe pembayaran
    final filteredOrders = allOrders.where((order) {
      final cocokSearch = _searchQuery.isEmpty ||
          order.kode_transaksi.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (order.mobil?.merk ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (order.mobil?.type ?? '').toLowerCase().contains(_searchQuery.toLowerCase());

      final cocokType = _selectedType == "Semua" ||
          order.type_pembayaran == _selectedType;

      return cocokSearch && cocokType;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔎 Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: "Cari kode transaksi atau mobil...",
                  prefixIcon: const Icon(Iconsax.search_normal),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _searchQuery = "";
                        _searchController.clear();
                      });
                    },
                  )
                      : null,
                ),
              ),
            ),

            // 📌 Filter Tipe Pembayaran
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(title: "Metode Pembayaran"),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: typeList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final type = typeList[index];
                  final isSelected = type == _selectedType;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedType = type;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? _getFilterColor(type) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? _getFilterColor(type) : Colors.grey.shade300,
                        ),
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: _getFilterColor(type).withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          type[0].toUpperCase() + type.substring(1),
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

            // 📋 Daftar Order
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SectionHeader(title: "Daftar Transaksi"),
                  Row(
                    children: [
                      Text(
                        "Total: ${filteredOrders.length}",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Tombol refresh
                      IconButton(
                        icon: const Icon(Iconsax.refresh),
                        onPressed: () {
                          _refreshData();
                        },
                        iconSize: 20,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                color: const Color(0xFF0786e0),
                child: orderProvider.isLoadingOrder
                    ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0786e0)),))
                    : filteredOrders.isEmpty
                    ? ListView(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 100),
                        Icon(
                          Iconsax.receipt_search,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty || _selectedType != "Semua"
                              ? "Tidak ada transaksi yang sesuai"
                              : "Belum ada transaksi",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_searchQuery.isNotEmpty || _selectedType != "Semua")
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _searchQuery = "";
                                _selectedType = "Semua";
                                _searchController.clear();
                              });
                            },
                            child: const Text("Reset pencarian"),
                          ),
                      ],
                    ),
                  ],
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                            context, '/order/${order.kode_transaksi}');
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
                              child: order.mobil?.gambar_url != null && order.mobil!.gambar_url!.isNotEmpty
                                  ? Image.network(
                                order.mobil!.gambar_url!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return _buildPlaceholderImage();
                                },
                              )
                                  : _buildPlaceholderImage(),
                            ),
                            const SizedBox(width: 12),

                            // ℹ️ Info Order
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Kode Transaksi & Tipe Pembayaran
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            order.kode_transaksi,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getTypeColor(order.type_pembayaran).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _getTypeColor(order.type_pembayaran),
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            order.type_pembayaran[0].toUpperCase() +
                                            order.type_pembayaran.substring(1).toLowerCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: _getTypeColor(order.type_pembayaran),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Info Mobil
                                    Text(
                                      "${order.mobil?.merk ?? 'Mobil'} - ${order.mobil?.type ?? 'Tidak Diketahui'}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),

                                    // Tanggal Bayar
                                    Text(
                                      "${order.tanggal_bayar}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 6),

                                    // Total Harga
                                    Text(
                                      CurrencyFormat.convertToIdr(int.tryParse(order.total_harga) ?? 0, 0),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const Padding(
                              padding: EdgeInsets.only(right: 12),
                              child: Icon(
                                Iconsax.arrow_right_3,
                                color: Colors.grey,
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk placeholder gambar
  Widget _buildPlaceholderImage() {
    return Container(
      width: 120,
      height: 120,
      color: Colors.grey[200],
      child: const Icon(Iconsax.receipt, size: 40, color: Colors.grey),
    );
  }

  // Helper function untuk mendapatkan warna badge pada card
  Color _getTypeColor(String typePembayaran) {
    switch (typePembayaran.toLowerCase()) {
      case "cash":
        return Colors.green;
      case "kredit":
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

// Helper function untuk mendapatkan warna filter kategori
  Color _getFilterColor(String type) {
    switch (type.toLowerCase()) {
      case "semua":
        return Colors.blue;
      case "cash":
        return Colors.green;
      case "kredit":
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}