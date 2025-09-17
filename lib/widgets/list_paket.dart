import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/paket_model.dart';

class ListPaket extends StatelessWidget {
  final PaketModel paket;
  const ListPaket({super.key, required this.paket});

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
        title: Text(paket.kodePaket.toString(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        // subtitle: Text(
        //   CurrencyFormat.convertToIdr(int.parse(paket.harga_min.toString()), 0) +
        //       ' - ' +
        //       CurrencyFormat.convertToIdr(int.parse(paket.harga_max.toString()), 0),
        //   style: const TextStyle(fontSize: 13, color: Colors.grey),
        // ),
        trailing: Column(
          children: [
            Text(
              paket.uangMuka.toString() + '% Uang Muka',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
            ),
            Text(
              paket.bunga.toString() + '% Bunga',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
            ),
          ],
        ),
      ),
    );
  }
}
