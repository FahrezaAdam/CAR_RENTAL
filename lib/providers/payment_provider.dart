import 'package:flutter/material.dart';
import '../models/payment_model.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final _service = PaymentService.instance;
  List<PaymentModel> _myPayments = [], _allPayments = [];
  bool _isLoading = false, _isProcessing = false;
  String? _error;

  List<PaymentModel> get myPayments  => _myPayments;
  List<PaymentModel> get allPayments => _allPayments;
  bool get isLoading                 => _isLoading;
  bool get isProcessing              => _isProcessing;
  String? get error                  => _error;

  Future<void> loadMyPayments() async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _myPayments = await _service.getMyPayments();
      _isLoading = false; notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners();
    }
  }

  Future<void> loadAllPayments({String? status}) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      _allPayments = await _service.getAllPayments(status: status);
      _isLoading = false; notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false; notifyListeners();
    }
  }

  // ─── PERBAIKAN: SESUAIKAN DENGAN PARAMETER TEKS SWAGGER API ───
  Future<PaymentModel?> createPayment({
    required String bookingId,
    required String method,
    required String bankName,
    required String accountNumber,
    required String accountName,
    required String transactionId,
    String? notes,
  }) async {
    _isProcessing = true; _error = null; notifyListeners();
    try {
      // Oper semua parameter teks ke service baru
      final p = await _service.createPayment(
        bookingId: bookingId,
        method: method,
        bankName: bankName,
        accountNumber: accountNumber,
        accountName: accountName,
        transactionId: transactionId,
        notes: notes,
      );
      _myPayments.insert(0, p);
      _isProcessing = false; notifyListeners(); return p;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false; notifyListeners(); return null;
    }
  }

  Future<bool> verifyPayment(String id,
      {required bool approved, String? notes}) async {
    _isProcessing = true; _error = null; notifyListeners();
    try {
      final updated = await _service.verifyPayment(
          id, approved: approved, notes: notes);
      final i = _allPayments.indexWhere((p) => p.id == updated.id);
      if (i != -1) _allPayments[i] = updated;
      _isProcessing = false; notifyListeners(); return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isProcessing = false; notifyListeners(); return false;
    }
  }
}