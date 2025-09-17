import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/order_model.dart';
import 'package:m_victory_auto/utils/formatter.dart';

class ListOrder extends StatelessWidget {
  final orderModel order;
  const ListOrder({super.key, required this.order});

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
          child: Image.network(order.mobil?.gambar_url ?? '', width: 60, height: 60, fit: BoxFit.cover),
        ),
        title: Text(order.mobil?.type ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        subtitle: Text(order.type_pembayaran, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: Text(
          CurrencyFormat.convertToIdr(int.parse(order.mobil?.harga.toString() ?? '0'), 0),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0786e0)),
        ),
      ),
    );
  }
}
