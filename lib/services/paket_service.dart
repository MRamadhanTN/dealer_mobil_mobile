import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:m_victory_auto/models/paket_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaketService {
  static Future<List<PaketModel>> getPaket() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception("Token tidak ditemukan. User belum login?");
    }

    final url = Uri.parse("https://muhammad2.my.id/dealer-mobil/api/paket");

    final response = await http
        .get(url, headers: {"Content-Type": "application/json", "Authorization": 'Bearer $token'})
        .timeout(Duration(seconds: 5));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      List<PaketModel> paket = [];
      if (body["data"] != null) {
        body['data'].forEach((value) {
          paket.add(PaketModel.fromJson(value));
        });

        return paket;
      }
      return [];
    } else {
      throw Exception("Gagal memuat paket");
    }
  }
}
