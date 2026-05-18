import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/car_model.dart';

class CarCard extends StatelessWidget {
  final CarModel car;
  final VoidCallback onTap;
  const CarCard({super.key, required this.car, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(car.pricePerDay);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          
          // 1. Bungkus bagian gambar dengan Expanded dan hapus aturan height: 110
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: car.displayImage.isNotEmpty
                ? Image.network(car.displayImage,
                    width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : _placeholder(),
            ),
          ),
          
          // 2. Bagian detail teks tetap sama
          Padding(padding: const EdgeInsets.all(12), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6)),
                child: Text(car.type, style: const TextStyle(
                    color: AppTheme.primary, fontSize: 9, fontWeight: FontWeight.w600))),
              const Spacer(),
              Container(width: 8, height: 8,
                decoration: BoxDecoration(
                  color: car.available ? AppTheme.success : AppTheme.error,
                  shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 6),
            Text(car.fullName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.people_outline, size: 12, color: AppTheme.textSecondary),
              const SizedBox(width: 3),
              Text('${car.seats}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
              const SizedBox(width: 8),
              const Icon(Icons.settings_outlined, size: 12, color: AppTheme.textSecondary),
              const SizedBox(width: 3),
              Text(car.transmission, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            ]),
            const SizedBox(height: 8),
            Text(price, style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primary)),
            Text('/hari', style: TextStyle(
                fontSize: 9, color: AppTheme.textSecondary.withValues(alpha: 0.7))),
          ])),
        ]),
      ),
    );
  }

  // 3. Pastikan width pada placeholder dibuat rata sepenuh kontainer
  Widget _placeholder() => Container(
    width: double.infinity,
    color: const Color(0xFFEFF6FF),
    child: const Center(child: Icon(Icons.directions_car_outlined,
        size: 48, color: Color(0xFFBFDBFE))));
}