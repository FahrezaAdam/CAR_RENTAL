class CarModel {
  final String id, name, brand, type, transmission, fuelType;
  final int year, seats;
  final double pricePerDay;
  final bool available;
  final String? description, plateNumber;
  final List<String> images;

  CarModel({required this.id, required this.name, required this.brand,
      required this.type, required this.year, required this.pricePerDay,
      required this.seats, required this.transmission, required this.fuelType,
      required this.available, required this.images,
      this.description, this.plateNumber});

  factory CarModel.fromJson(Map<String, dynamic> j) {
    List<String> imgs = [];
    if (j['images'] is List) imgs = List<String>.from(j['images']);
    else if (j['image'] != null) imgs = [j['image'].toString()];

    return CarModel(
      id:           j['id']?.toString() ?? j['_id']?.toString() ?? '',
      name:         j['name'] ?? '',
      brand:        j['brand'] ?? '',
      type:         j['type'] ?? j['category'] ?? '',
      year:         int.tryParse(j['year']?.toString() ?? '0') ?? 0,
      pricePerDay:  double.tryParse(
                      j['price_per_day']?.toString() ??
                      j['pricePerDay']?.toString() ?? '0') ?? 0,
      seats:        int.tryParse(j['seats']?.toString() ?? '4') ?? 4,
      transmission: j['transmission'] ?? 'Manual',
      fuelType:     j['fuel_type'] ?? j['fuelType'] ?? 'Bensin',
      available:    j['available'] ?? j['is_available'] ?? true,
      description:  j['description'],
      images:       imgs,
      plateNumber:  j['plate_number'] ?? j['plateNumber'],
    );
  }

  String get displayImage => images.isNotEmpty ? images.first : '';
  String get fullName => '$brand $name';
}