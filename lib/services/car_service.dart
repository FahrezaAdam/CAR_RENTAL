import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/car_model.dart';
import 'auth_service.dart';

class CarService {
  static final CarService instance = CarService._();
  CarService._();

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await AuthService.instance.getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  Future<List<CarModel>> getCars({String? search, String? type}) async {
    String ep = ApiConfig.cars;
    final q = <String>[];
    if (search != null && search.isNotEmpty) q.add('search=$search');
    if (type != null && type.isNotEmpty) q.add('type=$type');
    if (q.isNotEmpty) ep += '?${q.join('&')}';

    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$ep'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && body['success'] != true) {
      throw Exception(body['message'] ?? 'Gagal memuat mobil');
    }

    List list = [];
    if (body['data'] is List) {
      list = body['data'];
    } else if (body['data'] is Map) {
      list = body['data']['data'] ??
          body['data']['cars'] ??
          body['data']['results'] ??
          [];
    } else if (body['cars'] is List) {
      list = body['cars'];
    }

    return list.map((e) => CarModel.fromJson(e)).toList();
  }

  Future<CarModel> getCarDetail(String id) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cars}/$id'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal memuat detail');
    }
    final data = body['data'] ?? body['car'] ?? body;
    return CarModel.fromJson(data is Map<String, dynamic> ? data : body);
  }

  Future<CarModel> createCar(Map<String, dynamic> data) async {
    final token = await AuthService.instance.getToken();
    final payload = _buildPayload(data);

    print('[CarService] createCar payload: ${jsonEncode(payload)}');

    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cars}'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 30));

    print('[CarService] createCar status: ${res.statusCode}');
    print('[CarService] createCar response: ${res.body}');

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(body['message'] ?? 'Gagal menambah mobil');
    }
    final d = body['data'] ?? body['car'] ?? body;
    return CarModel.fromJson(d is Map<String, dynamic> ? d : body);
  }

  Future<CarModel> updateCar(String id, Map<String, dynamic> data) async {
    final token = await AuthService.instance.getToken();
    final payload = _buildPayload(data);

    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cars}/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 30));

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode != 200) {
      throw Exception(body['message'] ?? 'Gagal update mobil');
    }
    final d = body['data'] ?? body['car'] ?? body;
    return CarModel.fromJson(d is Map<String, dynamic> ? d : body);
  }

  Future<void> deleteCar(String id) async {
    final token = await AuthService.instance.getToken();
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.cars}/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 30));

    if (res.statusCode != 200 && res.statusCode != 204) {
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      throw Exception(body['message'] ?? 'Gagal hapus mobil');
    }
  }

  // Mapping form data → format API
  Map<String, dynamic> _buildPayload(Map<String, dynamic> data) {
    // Images — hanya kirim yang benar-benar URL valid
    final rawImages = data['images'];
    List<String> images = [];
    if (rawImages is List) {
      images = rawImages
          .map((e) => e.toString().trim())
          .where((e) =>
              e.isNotEmpty &&
              (e.startsWith('http://') || e.startsWith('https://')))
          .toList();
    }

    // Fuel: form "Bensin/Solar/Listrik/Hybrid" → API lowercase
    final fuelRaw =
        (data['fuel_type'] ?? data['fuel'] ?? 'bensin').toString().toLowerCase();
    // Mapping label Indonesia → enum API
    const fuelMap = {
      'bensin': 'gasoline',
      'solar':  'diesel',
      'listrik': 'electric',
      'hybrid':  'hybrid',
      // fallback kalau sudah dalam bahasa Inggris
      'gasoline': 'gasoline',
      'diesel':   'diesel',
      'electric': 'electric',
    };
    final fuel = fuelMap[fuelRaw] ?? 'gasoline';

    final transmissionRaw =
        (data['transmission'] ?? 'manual').toString().toLowerCase();
    const transmissionMap = {
      'automatic': 'automatic', 'manual': 'manual', 'otomatis': 'automatic',
    };
    final transmission = transmissionMap[transmissionRaw] ?? 'manual';
    final type = (data['type'] ?? 'sedan').toString().toLowerCase();

    final features = data['features'] is List
        ? List<String>.from(data['features'])
        : <String>[];

    final payload = <String, dynamic>{
      'name':        (data['name'] ?? '').toString().trim(),
      'brand':       (data['brand'] ?? '').toString().trim(),
      'model':       (data['model'] ?? data['name'] ?? '').toString().trim(),
      'type':        type,
      'year':        int.tryParse(data['year']?.toString() ?? '') ?? 0,
      'pricePerDay': double.tryParse(
                       (data['price_per_day'] ?? data['pricePerDay'] ?? 0)
                           .toString()) ?? 0,
      'seats':       int.tryParse(data['seats']?.toString() ?? '') ?? 4,
      'transmission': transmission,
      'fuel':        fuel,
      'mileage':     int.tryParse(data['mileage']?.toString() ?? '') ?? 0,
      'features':    features,
      'description': (data['description'] ?? '').toString().trim(),
      'location':    (data['location'] ?? '').toString().trim(),
      'available':   data['available'] ?? true,
      'images':      images,
    };

    // Opsional — hanya kirim kalau ada isinya
    final plate =
        (data['plate_number'] ?? data['licensePlate'] ?? '').toString().trim();
    if (plate.isNotEmpty) payload['licensePlate'] = plate;

    final color = (data['color'] ?? '').toString().trim();
    if (color.isNotEmpty) payload['color'] = color;

    return payload;
  }
}