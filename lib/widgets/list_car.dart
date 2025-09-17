import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/mobil_model.dart';
import 'package:m_victory_auto/utils/formatter.dart';

class ListCar extends StatelessWidget {
  final mobilModel mobil;
  const ListCar({super.key, required this.mobil});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(mobil.gambar_url ?? '', width: 60, height: 60, fit: BoxFit.cover),
        ),
        title: Text(mobil.type ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        subtitle: Text(mobil.merk ?? '', style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: Text(
          CurrencyFormat.convertToIdr(int.parse(mobil.harga.toString()), 0),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
        ),
      ),
    );
  }
}
