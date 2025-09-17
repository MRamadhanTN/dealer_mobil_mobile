import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/mobil_model.dart';
import 'package:m_victory_auto/models/paket_model.dart';
import 'package:m_victory_auto/models/requests/order_request.dart';
import 'package:m_victory_auto/services/mobil_service.dart';

class MobilProvider extends ChangeNotifier {
  List<mobilModel> _mobil = [];
  bool _isLoadingMobil = true;
  List<mobilModel> _merk = [];
  bool _isLoadingMerk = true;
  mobilModel? _mobilShow;
  bool _isLoadingMobilShow = true;
  bool _isSuccessOrder = false;
  bool _isLoadingOrder = true;

  // getter
  List<mobilModel> get mobil => _mobil;
  bool get isLoadingMobil => _isLoadingMobil;
  List<mobilModel> get merk => _merk;
  bool get isLoadingMerk => _isLoadingMerk;
  mobilModel? get mobilShow => _mobilShow;
  bool get isLoadingMobilShow => _isLoadingMobilShow;
  bool get isSuccessOrder => _isSuccessOrder;
  bool get loadingOrder => _isLoadingOrder;

  PaketModel? _selectedPaket; // <-- Add this state variable
  PaketModel? get selectedPaket => _selectedPaket;

  set selectedPaket(PaketModel? paket) {
    _selectedPaket = paket;
    notifyListeners(); // Notify all listeners about the change
  }

  Future<void> loadMobil() async {
    _isLoadingMobil = true;
    notifyListeners();
    _mobil = await mobilService.getMobil();
    _isLoadingMobil = false;
    notifyListeners();
  }

  Future<void> loadShowMobil(String kode) async {
    _isLoadingMobilShow = true;
    notifyListeners();
    _mobilShow = await mobilService.showMobil(kode);
    _isLoadingMobilShow = false;
    notifyListeners();
  }

  Future<void> orderMobil(OrderRequest orderRequest) async {
    _isLoadingMobil = true;
    _isLoadingOrder = false;
    notifyListeners();
    _isSuccessOrder = await mobilService.orderMobil(orderRequest);
    _isLoadingMobil = false;
    _isLoadingOrder = true;
    notifyListeners();
  }
}
