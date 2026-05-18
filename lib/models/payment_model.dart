import 'booking_model.dart';

class PaymentModel {
  final String id, bookingId, method, status;
  final double amount;
  final String? proofImage;
  final DateTime? paymentDate, createdAt;
  final BookingModel? booking;

  // ─── TAMBAHAN PROPERTI MANUAL (SWAGGER API) ───
  final String? bankName;
  final String? accountName;
  final String? accountNumber;
  final String? transactionId;
  final String? notes;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.amount,
    required this.method,
    required this.status,
    this.proofImage,
    this.paymentDate,
    this.booking,
    this.createdAt,
    // ─── TAMBAHKAN DI CONSTRUCTOR ───
    this.bankName,
    this.accountName,
    this.accountNumber,
    this.transactionId,
    this.notes,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> j) {
    BookingModel? booking;
    if (j['booking'] is Map) booking = BookingModel.fromJson(j['booking']);

    return PaymentModel(
      id:          j['id']?.toString() ?? j['_id']?.toString() ?? '',
      bookingId:   j['booking_id']?.toString() ?? j['bookingId']?.toString() ??
                   (j['booking'] is Map ? j['booking']['id']?.toString() ?? '' : ''),
      amount:      double.tryParse(j['amount']?.toString() ?? '0') ?? 0,
      method:      j['method'] ?? j['payment_method'] ?? '',
      status:      j['status'] ?? 'unpaid',
      proofImage:  j['proof_image'] ?? j['proofImage'] ?? j['payment_proof'],
      paymentDate: DateTime.tryParse(j['payment_date'] ?? j['paymentDate'] ?? ''),
      booking:     booking,
      createdAt:   DateTime.tryParse(j['created_at'] ?? j['createdAt'] ?? ''),
      
      // ─── MAPPING DATA MANUAL DARI BACKEND DENGAN FORMAT CAMELCASE/SNAKE ───
      bankName:      j['bankName'] ?? j['bank_name'],
      accountName:   j['accountName'] ?? j['account_name'],
      accountNumber: j['accountNumber']?.toString() ?? j['account_number']?.toString(),
      transactionId: j['transactionId']?.toString() ?? j['transaction_id']?.toString(),
      notes:         j['notes'],
    );
  }
}