import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/booking_model.dart';
import 'auth_service.dart';

class BookingService {
  static final BookingService instance = BookingService._();
  BookingService._();

  Future<Map<String, String>> _headers() async {
    final token = await AuthService.instance.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

Future<List<BookingModel>> getMyBookings() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookings}'), 
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal memuat booking');
    }

    List list = [];
    if (body['data'] is List) {
      list = body['data'];
    } else if (body['data'] is Map) {
      list = body['data']['data'] ?? body['data']['bookings'] ?? body['data']['results'] ?? [];
    } else if (body['bookings'] is List) {
      list = body['bookings'];
    }

    return list.map((e) => BookingModel.fromJson(e)).toList();
  }

  Future<List<BookingModel>> getAllBookings({String? status}) async {
    String ep = ApiConfig.bookings;
    if (status != null && status.isNotEmpty && status != 'Semua') {
      ep += '?status=${status.toLowerCase()}';
    }

    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$ep'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal memuat booking');
    }

    // Ekstraksi List yang lebih aman
    List list = [];
    if (body['data'] is List) {
      list = body['data'];
    } else if (body['data'] is Map) {
      list = body['data']['data'] ?? body['data']['bookings'] ?? body['data']['results'] ?? [];
    } else if (body['bookings'] is List) {
      list = body['bookings'];
    }

    return list.map((e) => BookingModel.fromJson(e)).toList();
  }

  Future<BookingModel> createBooking({
    required String carId, 
    required DateTime startDate, 
    required DateTime endDate, 
    String? notes,
  }) async {
    // FIX: Format disamakan persis 100% dengan Swagger API
    final Map<String, dynamic> reqBody = {
      'car': carId, 
      'startDate': startDate.toIso8601String().split('T')[0],
      'endDate': endDate.toIso8601String().split('T')[0],
      'pickupLocation': 'Kantor Utama', 
      'returnLocation': 'Kantor Utama',  
      'notes': notes ?? '',
    };

    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookings}'),
      headers: await _headers(),
      body: jsonEncode(reqBody),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal membuat pesanan.');
    }

    final data = body['data'] ?? body['booking'] ?? body;
    // Mengembalikan objek sementara (mungkin tidak lengkap dari backend)
    return BookingModel.fromJson(data is Map<String, dynamic> ? data : body);
  }

  Future<BookingModel> updateStatus(String id, String status, {String? reason}) async {
    String endpointSuffix = '';
    final s = status.toLowerCase();
    
    if (s.contains('cancel') || s == 'tolak') {
      endpointSuffix = '/cancel';
    } else if (s.contains('confirm')) {
      endpointSuffix = '/confirm';
    } else if (s.contains('complete') || s == 'selesai') {
      endpointSuffix = '/complete';
    } else {
      endpointSuffix = '/$s';
    }

    Map<String, dynamic> reqBody = {};
    if (endpointSuffix == '/cancel') {
      reqBody['reason'] = reason ?? 'Ditolak oleh admin';
    }

    // 3. Tembak API
    final res = await http.put( 
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookings}/$id$endpointSuffix'), 
      headers: await _headers(),
      body: reqBody.isNotEmpty ? jsonEncode(reqBody) : null,
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal update status');
    }
    
    final data = body['data'] ?? body['booking'] ?? body;
    return BookingModel.fromJson(data is Map<String, dynamic> ? data : body);
  }
}