import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final _service = BookingService.instance;
  List<BookingModel> _myBookings = [], _allBookings = [];
  bool _isLoading = false, _isCreating = false;
  String? _error;

  List<BookingModel> get myBookings  => _myBookings;
  List<BookingModel> get allBookings => _allBookings;
  bool get isLoading                 => _isLoading;
  bool get isCreating                => _isCreating;
  String? get error                  => _error;

  Future<void> loadMyBookings() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _myBookings = await _service.getMyBookings();
      _isLoading = false; notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners();
    }
  }

  Future<void> loadAllBookings({String? status}) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _allBookings = await _service.getAllBookings(status: status);
      _isLoading = false; notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners();
    }
  }

  Future<BookingModel?> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    String? notes,
  }) async {
    _isCreating = true; 
    _error = null; 
    notifyListeners();
    try {
      await _service.createBooking(
          carId: carId, startDate: startDate, endDate: endDate, notes: notes);
      
      await Future.delayed(const Duration(milliseconds: 600));
      
      await loadMyBookings();
      
      _isCreating = false; 
      notifyListeners(); 
      
      return _myBookings.isNotEmpty ? _myBookings.first : null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isCreating = false; 
      notifyListeners(); 
      return null;
    }
  }

  Future<bool> updateStatus(String id, String status) async {
    _error = null;
    try {
      final updated = await _service.updateStatus(id, status);
      _updateLists(updated); notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners(); return false;
    }
  }

  Future<bool> cancelBooking(String id) => updateStatus(id, 'cancelled');

  void _updateLists(BookingModel b) {
    final i1 = _myBookings.indexWhere((x) => x.id == b.id);
    if (i1 != -1) _myBookings[i1] = b;
    final i2 = _allBookings.indexWhere((x) => x.id == b.id);
    if (i2 != -1) _allBookings[i2] = b;
  }
}