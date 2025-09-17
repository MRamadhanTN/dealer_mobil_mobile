import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:m_victory_auto/screens/home_screen.dart';
import 'package:m_victory_auto/screens/mobil_screen.dart';
import 'package:m_victory_auto/screens/order_screen.dart';
import 'package:m_victory_auto/screens/profile_screen.dart';

class BottomNavbar extends StatefulWidget {
  final int page;
  final int? merk;
  const BottomNavbar({super.key, required this.page, this.merk});

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  int _currentIndex = 0;
  int merk = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.page;
    merk = widget.merk ?? 0;
  }

  List<Widget> get _pages => [HomeScreen(), MobilScreen(merk: merk), OrderScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: ConvexAppBar(
        style: TabStyle.reactCircle,
        backgroundColor: const Color(0xFF0786e0),
        items: const [
          TabItem(icon: Iconsax.home, title: 'Home'),
          TabItem(icon: Iconsax.car, title: 'Mobil'),
          TabItem(icon: Iconsax.money, title: 'Order'),
          TabItem(icon: Iconsax.user, title: 'Profile'),
        ],
        initialActiveIndex: _currentIndex,
        onTap: (int i) {
          setState(() {
            if (i == 1) {
              merk = 0;
            }
            _currentIndex = i;
          });
        },
      ),
    );
  }
}
