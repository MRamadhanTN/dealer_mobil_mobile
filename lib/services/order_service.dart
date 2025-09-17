import 'dart:async';
import 'dart:convert';

import 'package:m_victory_auto/models/order_model.dart';
import 'package:m_victory_auto/public/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class OrderService {
  static Future<List<orderModel>> getOrder() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }
      final uri = Uri.parse(AppUrl.url + '/order');

      var response = await http
          .get(uri, headers: {"Content-Type": "application/json", "Authorization": 'Bearer $token'})
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        List<orderModel> order = [];

        if (data['data'] != null) {
          data['data'].forEach((value) {
            print(value);
            order.add(orderModel.fromJson(value));
          });
        }

        return order;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
    } catch (e) {
      print("Terjadi kesalahan: $e");
      rethrow;
    }
  }

  static Future<orderModel> showOrder(String kode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final uri = Uri.parse(AppUrl.url + '/order/$kode');
      var response = await http
          .get(uri, headers: {"Content-Type": "application/json", "Authorization": 'Bearer $token'})
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        orderModel order = orderModel.fromJson(data['data']);
        print(data['data']);

        return order;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
    } catch (e) {
      print("Terjadi kesalahan: $e");
      rethrow;
    }
  }

  static Future<bool> updateCicilan(String trx, String kode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception("Token tidak ditemukan. User belum login?");
      }

      final uri = Uri.parse(AppUrl.url + '/update-cicilan/$trx/$kode');
      var response = await http
          .post(uri, headers: {"Content-Type": "application/json", "Authorization": 'Bearer $token'})
          .timeout(Duration(seconds: 5));

      final data = json.decode(response.body);
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        return true;
      } else {
        throw Exception("Gagal mengambil data: ${response.statusCode} - ${data['data']}");
      }
    } on TimeoutException catch (_) {
      throw Exception("request timed out");
    } catch (e) {
      print("Terjadi kesalahan: $e");
      return false;
    }
  }
}
