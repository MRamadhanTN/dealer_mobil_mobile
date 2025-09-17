import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/paket_model.dart';
import 'package:m_victory_auto/services/paket_service.dart';

class PaketProvider extends ChangeNotifier {
  List<PaketModel> _paket = [];
  bool _isLoadingPaket = true;

  List<PaketModel> get paket => _paket;
  bool get isLoadingPaket => _isLoadingPaket;

  Future<void> loadPaket() async {
    _isLoadingPaket = true;
    notifyListeners();

    _paket = await PaketService.getPaket();

    _isLoadingPaket = false;
    notifyListeners();
  }
}
