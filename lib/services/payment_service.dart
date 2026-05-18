import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/payment_model.dart';
import 'auth_service.dart';

class PaymentService {
  static final PaymentService instance = PaymentService._();
  PaymentService._();

  Future<Map<String, String>> _headers() async {
    final token = await AuthService.instance.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<PaymentModel>> getMyPayments() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.myPayments}'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal memuat pembayaran');
    }

    List list = [];
    if (body['data'] is List) {
      list = body['data'];
    } else if (body['data'] is Map) {
      list = body['data']['data'] ?? body['data']['payments'] ?? body['data']['results'] ?? [];
    } else if (body['payments'] is List) {
      list = body['payments'];
    }

    return list.map((e) => PaymentModel.fromJson(e)).toList();
  }

  Future<List<PaymentModel>> getAllPayments({String? status}) async {
    String ep = ApiConfig.payments;
    if (status != null && status.isNotEmpty && status != 'Semua') {
      ep += '?status=${status.toLowerCase()}';
    }

    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$ep'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal memuat pembayaran');
    }

    List list = [];
    if (body['data'] is List) {
      list = body['data'];
    } else if (body['data'] is Map) {
      list = body['data']['data'] ?? body['data']['payments'] ?? body['data']['results'] ?? [];
    } else if (body['payments'] is List) {
      list = body['payments'];
    }

    return list.map((e) => PaymentModel.fromJson(e)).toList();
  }

// PERBAIKAN 1: Pastikan menggunakan http.post (bukan http.put) untuk membuat pembayaran baru
  Future<PaymentModel> createPayment({
    required String bookingId,
    required String method,
    required String bankName,
    required String accountNumber,
    required String accountName,
    required String transactionId,
    String? notes,
  }) async {
    final Map<String, dynamic> reqBody = {
      'bookingId': bookingId,
      'method': method,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      'transactionId': transactionId,
      'notes': notes ?? '',
    };

    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/payments'), 
      headers: await _headers(), 
      body: jsonEncode(reqBody),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal memproses pembayaran.');
    }
    
    final data = body['data'] ?? body['payment'] ?? body;
    return PaymentModel.fromJson(data is Map<String, dynamic> ? data : body);
  }

  Future<PaymentModel> verifyPayment(String id,
      {required bool approved, String? notes}) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/payments/$id/verify'),
      headers: await _headers(),
      body: jsonEncode({
        'status': approved ? 'success' : 'failed', 
        'notes': notes ?? (approved ? 'Diverifikasi oleh admin' : 'Ditolak oleh admin'),
      }),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal verifikasi pembayaran');
    }
    
    final data = body['data'] ?? body['payment'] ?? body;
    return PaymentModel.fromJson(data is Map<String, dynamic> ? data : body);
  }
}