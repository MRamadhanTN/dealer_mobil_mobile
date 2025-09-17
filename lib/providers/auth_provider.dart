import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/requests/register_request.dart';
import 'package:m_victory_auto/public/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isVerified = false;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isVerified => _isVerified;

  // ================= LOGIN =================
  Future<void> login(String email, String password) async {
    _errorMessage = '';
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(AppUrl.url + '/login'),
        body: json.encode({'email': email, 'password': password}),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode <= 299) {
        _user = UserModel.fromJson(data['data']);
        _isAuthenticated = true;
        await saveLoginData(_user!.token!, _user!.name!);
      } else {
        _isAuthenticated = false;
        _errorMessage = _parseError(data['data']);
      }
    } on TimeoutException catch (_) {
      _errorMessage = 'Koneksi ke server timeout';
      _isAuthenticated = false;
    } catch (error) {
      _errorMessage = 'Error occurred: $error';
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= REGISTER =================
  Future<bool> register(RegisterRequest request) async {
    _errorMessage = '';
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(AppUrl.url + '/register'),
        body: json.encode(request.toJson()),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode <= 299 && data['status'] == true) {
        // Simpan user & token
        _user = UserModel.fromJson(data['data']);
        _isAuthenticated = true;
        await saveLoginData(_user!.token!, _user!.name!); // token harus ada

        // user baru biasanya verifiedAt null
        _isVerified = _user!.verifiedAt != null;

        print("token register: ${_user?.token}");
        return true;
      } else {
        _isAuthenticated = false;
        _errorMessage = _parseError(data['data'] ?? data['message']);
        return false;
      }
    } on TimeoutException catch (_) {
      _errorMessage = 'Koneksi ke server timeout';
      return false;
    } catch (error) {
      _errorMessage = 'Error occurred: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= VERIFY EMAIL =================
  Future<bool> verifyEmail(String code) async {
    _errorMessage = '';
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        _errorMessage = "Token tidak ditemukan. User belum login?";
        _isVerified = false;
        return false;
      }

      final response = await http.post(
        Uri.parse(AppUrl.url + '/verify-email'),
        body: json.encode({'token': code}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode <= 299) {
        _user = UserModel.fromJson(data['data']);
        _isVerified = true;
        return true;
      } else {
        _isVerified = false;
        _errorMessage = 'Kode verifikasi salah atau kadaluarsa';
        return false;
      }
    } on TimeoutException catch (_) {
      _errorMessage = 'Koneksi ke server timeout';
      _isVerified = false;
      return false;
    } catch (error) {
      _errorMessage = 'Error occurred: $error';
      _isVerified = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= LOGOUT =================
  Future<bool> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return false;

      final response = await http.post(
        Uri.parse(AppUrl.url + '/logout'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode >= 200 && response.statusCode <= 299) {
        _user = null;
        _isAuthenticated = false;
        _isVerified = false;
        await prefs.remove('token');
        await prefs.remove('name');
        return true;
      } else {
        return false;
      }
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= GET PROFILE =================
  Future<bool> me() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        _isAuthenticated = false;
        return false;
      }

      final response = await http.get(
        Uri.parse(AppUrl.url + '/me'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5));

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode <= 299) {
        _user = UserModel.fromJson(data['data']);
        _isAuthenticated = true;
        _isVerified = _user!.verifiedAt != null;
        return true;
      } else {
        _isAuthenticated = false;
        _errorMessage = _parseError(data['data']);
        return false;
      }
    } catch (_) {
      _isAuthenticated = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= UPDATE PROFILE =================
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String telp,
    required String alamat,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        _errorMessage = "Token tidak ditemukan. User belum login?";
        return false;
      }

      final response = await http.put(
        Uri.parse(AppUrl.url + '/profile/update'),
        body: json.encode({
          "nama": name,
          "email": email,
          "telp": telp,
          "alamat": alamat,
        }),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ).timeout(const Duration(seconds: 5));

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode <= 299) {
        _user = UserModel.fromJson(data['data']); // update user di provider
        notifyListeners();
        return true;
      } else {
        _errorMessage = _parseError(data['data'] ?? data['message']);
        return false;
      }
    } on TimeoutException catch (_) {
      _errorMessage = "Koneksi ke server timeout";
      return false;
    } catch (error) {
      _errorMessage = "Error occurred: $error";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= HELPERS =================
  Future<void> saveLoginData(String token, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('name', name);
  }

  String _parseError(dynamic data) {
    if (data == null) return "Terjadi kesalahan tidak diketahui";
    if (data is Map<String, dynamic>) {
      return data.values.map((e) => e.toString()).join("\n");
    }
    return data.toString();
  }
}
