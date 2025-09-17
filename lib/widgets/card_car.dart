import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/mobil_model.dart';
import 'package:m_victory_auto/utils/formatter.dart';

class CardCar extends StatelessWidget {
  final mobilModel mobil;
  const CardCar({super.key, required this.mobil});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(mobil.gambar_url.toString(), height: 120, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mobil.merk.toString(), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                const SizedBox(height: 4),
                Text(mobil.type.toString(), style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormat.convertToIdr(int.parse(mobil.harga.toString()), 0),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
