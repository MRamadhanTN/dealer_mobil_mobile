import 'package:flutter/material.dart';
import 'package:m_victory_auto/providers/auth_provider.dart';
import 'package:m_victory_auto/providers/mobil_provider.dart';
import 'package:m_victory_auto/providers/order_provider.dart';
import 'package:m_victory_auto/providers/paket_provider.dart';
import 'package:m_victory_auto/screens/mobil_detail_screen.dart';
import 'package:m_victory_auto/screens/order_detail_screen.dart';
import 'package:m_victory_auto/screens/rule_screen.dart';
import 'package:m_victory_auto/widgets/bottom_navigation.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MobilProvider()),
        ChangeNotifierProvider(create: (_) => PaketProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: VictoryAutoApp(),
    ),
  );
}

class VictoryAutoApp extends StatelessWidget {
  const VictoryAutoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Victory Auto",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent, brightness: Brightness.light),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontFamily: 'Poppins')),
      ),
      // sekarang pertama kali aplikasi dibuka -> SplashScreen
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/rules': (context) => const RulesScreen(),
        '/login': (context) => LoginScreen(),
        '/home': (context) => const BottomNavbar(page: 1),
        '/mobil': (context) => const BottomNavbar(page: 2),
        '/order': (context) => const BottomNavbar(page: 3),
        '/profile': (context) => const BottomNavbar(page: 4),
      },
      // route parameter
      onGenerateRoute: (RouteSettings settings) {
        // Parsing rute dan mengekstrak parameter
        final Uri uri = Uri.parse(settings.name ?? '');
        if (uri.pathSegments.length == 2) {
          final kode = uri.pathSegments[1]; // Ambil parameter kode dari path
          print(kode);

          if (uri.pathSegments.first == 'mobil')
            return MaterialPageRoute(builder: (context) => MobilDetailScreen(kode: kode));

          if (uri.pathSegments.first == 'order')
            return MaterialPageRoute(builder: (context) => OrderDetailScreen(kode: kode));
        }
        return null;
      },
    );
  }
}
