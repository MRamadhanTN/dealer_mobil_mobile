import 'package:flutter/material.dart';
import 'package:m_victory_auto/models/order_model.dart';
import 'package:m_victory_auto/services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  List<orderModel> _order = [];
  bool _isLoadingOrder = true;
  orderModel? _orderShow;
  bool _isLoadingOrderShow = true;
  bool _isUpdateSuccess = false;

  // getter
  List<orderModel> get order => _order;
  bool get isLoadingOrder => _isLoadingOrder;
  orderModel? get orderShow => _orderShow;
  bool get isLoadingOrderShow => _isLoadingOrderShow;
  bool get isUpdateSuccess => _isUpdateSuccess;

  Future<void> loadOrder() async {
    _isLoadingOrder = true;
    notifyListeners();
    _order = await OrderService.getOrder();
    _isLoadingOrder = false;
    notifyListeners();
  }

  Future<void> loadShowOrder(String kode) async {
    _isLoadingOrderShow = true;
    notifyListeners();
    _orderShow = await OrderService.showOrder(kode);
    _isLoadingOrderShow = false;
    notifyListeners();
  }

  Future<void> updateCicilan(String trx, String kode) async {
    _isLoadingOrderShow = true;
    notifyListeners();

    final success = await OrderService.updateCicilan(trx, kode);
    _isUpdateSuccess = success;

    if (success) {
      // reload data terbaru supaya orderShow langsung ke-update
      await loadShowOrder(trx);
    }

    _isLoadingOrderShow = false;
    notifyListeners();
  }

  void resetUpdateFlag() {
    _isUpdateSuccess = false;
  }
}
