import 'package:flutter/material.dart';
import '../models/car_model.dart';
import '../services/car_service.dart';

class CarProvider extends ChangeNotifier {
  final _service = CarService.instance;
  List<CarModel> _cars = [];
  bool _isLoading = false;
  String? _error;
  String _search = '', _type = '';

  List<CarModel> get cars      => _cars;
  bool get isLoading           => _isLoading;
  String? get error            => _error;

  List<CarModel> get filtered => _cars.where((c) {
    final matchSearch = _search.isEmpty ||
        c.name.toLowerCase().contains(_search.toLowerCase()) ||
        c.brand.toLowerCase().contains(_search.toLowerCase());
    final matchType = _type.isEmpty ||
        c.type.toLowerCase() == _type.toLowerCase();
    return matchSearch && matchType;
  }).toList();

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  Future<void> loadCars() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _cars = await _service.getCars();
      _isLoading = false; notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners();
    }
  }

  void setSearch(String q) { _search = q; notifyListeners(); }
  void setType(String t)   { _type = t;   notifyListeners(); }
  void clearFilter()       { _search = ''; _type = ''; notifyListeners(); }

  // ── Tambah 3 method ini di bawah clearFilter() ────────────────────────────

  Future<bool> createCar(Map<String, dynamic> data) async {
    _isSaving = true; _error = null; notifyListeners();
    try {
      final car = await _service.createCar(data);
      _cars.insert(0, car);
      _isSaving = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isSaving = false; notifyListeners(); return false;
    }
  }

  Future<bool> updateCar(String id, Map<String, dynamic> data) async {
    _isSaving = true; _error = null; notifyListeners();
    try {
      final updated = await _service.updateCar(id, data);
      final i = _cars.indexWhere((c) => c.id == id);
      if (i != -1) _cars[i] = updated;
      _isSaving = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isSaving = false; notifyListeners(); return false;
    }
  }

  Future<bool> deleteCar(String id) async {
    _error = null;
    try {
      await _service.deleteCar(id);
      _cars.removeWhere((c) => c.id == id);
      notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners(); return false;
    }
  }
}