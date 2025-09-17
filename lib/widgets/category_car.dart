import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/mobil_model.dart';

class CategoryCar extends StatelessWidget {
  final IconData icon;
  final mobilModel mobil;
  const CategoryCar({super.key, required this.icon, required this.mobil});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      width: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF0786e0)),
          const SizedBox(height: 6),
          Text(
            mobil.merk.toString(),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
