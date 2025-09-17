import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:m_victory_auto/models/mobil_model.dart';
import 'package:m_victory_auto/models/requests/order_request.dart';
import 'package:m_victory_auto/public/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

class mobilService extends ChangeNotifier {
  static Future<List<mobilModel>> getMobil({String? merk}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final uri = Uri.parse(AppUrl.url + '/mobil').replace(queryParameters: merk != null ? {'merk': merk} : null);

      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        List<mobilModel> mobil = [];
        if (data['data'] != null) {
          data['data'].forEach((value) {
            mobil.add(mobilModel.fromJson(value));
          });
        }

        return mobil;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
    } catch (e) {
      rethrow; // atau return []; jika kamu ingin aplikasi tetap jalan tanpa error
    }
  }

  static Future<List<mobilModel>> getMerk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final response = await http
          .get(
            Uri.parse(AppUrl.url + '/mobil?only=warna,merk,type'),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          )
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        List<mobilModel> mobil = [];

        if (data['data'] != null) {
          data['data'].forEach((value) {
            mobil.add(mobilModel.addTypeFromJson(value));
          });
        }

        return mobil;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
    } catch (e) {
      throw Exception("Terjadi kesalahan: $e");
      // rethrow; // atau return []; jika kamu ingin aplikasi tetap jalan tanpa error
    }
  }

  static Future<mobilModel> showMobil(String kode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final response = await http
          .get(
            Uri.parse(AppUrl.url + '/mobil/$kode'),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          )
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        mobilModel mobil = mobilModel.fromJson(data['data']);

        return mobil;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
      // return false;
    } catch (e) {
      throw Exception("Terjadi kesalahan: $e");
      // rethrow; // atau return []; jika kamu ingin aplikasi tetap jalan tanpa error
    }
  }

  static Future<bool> orderMobil(OrderRequest orderRequest) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final response = await http
          .post(
            Uri.parse(AppUrl.url + '/new-order'),
            body: json.encode(orderRequest.toJson()),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          )
          .timeout(Duration(seconds: 5));

      // final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        return true;
      } else {
        return false;
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
      // return false;
    } catch (e) {
      return false;
    }
  }
}
