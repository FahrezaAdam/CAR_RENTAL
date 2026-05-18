import 'car_model.dart';
import 'user_model.dart';

class BookingModel {
  final String id, carId, userId, status;
  final DateTime startDate, endDate;
  final double totalPrice;
  final String? notes;
  final CarModel? car;
  final UserModel? user;
  final DateTime? createdAt;

  BookingModel({required this.id, required this.carId, required this.userId,
      required this.startDate, required this.endDate, required this.totalPrice,
      required this.status, this.notes, this.car, this.user, this.createdAt});

  factory BookingModel.fromJson(Map<String, dynamic> j) {
    CarModel? car;
    if (j['car'] is Map) car = CarModel.fromJson(j['car']);
    UserModel? user;
    if (j['user'] is Map) user = UserModel.fromJson(j['user']);

    return BookingModel(
      id:         j['id']?.toString() ?? j['_id']?.toString() ?? '',
      carId:      j['car_id']?.toString() ?? j['carId']?.toString() ??
                  (j['car'] is Map ? j['car']['id']?.toString() ?? '' : ''),
      userId:     j['user_id']?.toString() ?? j['userId']?.toString() ?? '',
      startDate:  DateTime.tryParse(j['start_date'] ?? j['startDate'] ?? '') ?? DateTime.now(),
      endDate:    DateTime.tryParse(j['end_date'] ?? j['endDate'] ?? '') ?? DateTime.now(),
      totalPrice: double.tryParse(j['total_price']?.toString() ??
                  j['totalPrice']?.toString() ?? '0') ?? 0,
      status:     j['status'] ?? 'pending',
      notes:      j['notes'],
      car:        car,
      user:       user,
      createdAt:  DateTime.tryParse(j['created_at'] ?? j['createdAt'] ?? ''),
    );
  }

  int get durationDays => endDate.difference(startDate).inDays.clamp(1, 9999);
}