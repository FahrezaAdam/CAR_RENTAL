import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/car_model.dart';
import '../booking/booking_form_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final CarModel car;
  const CarDetailScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final price = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
        .format(car.pricePerDay);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(slivers: [

        // App bar + gambar
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: car.displayImage.isNotEmpty
                ? Image.network(car.displayImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : _placeholder(),
          ),
        ),

        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Nama & status
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(car.fullName,
                      style: const TextStyle(fontSize: 22,
                          fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    Text(car.type,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: car.available
                          ? AppTheme.success.withOpacity(0.12)
                          : AppTheme.error.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      car.available ? 'Tersedia' : 'Tidak Tersedia',
                      style: TextStyle(
                        color: car.available ? AppTheme.success : AppTheme.error,
                        fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 20),

                // Harga
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primaryLight]),
                    borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const Icon(Icons.local_offer_outlined,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Harga Sewa',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(price, style: const TextStyle(
                          color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.w900)),
                    ]),
                    const Spacer(),
                    const Text('/ hari',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
                ),
                const SizedBox(height: 20),

                // Spesifikasi
                const Text('Spesifikasi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                  childAspectRatio: 2.8,
                  children: [
                    _SpecItem(Icons.calendar_today, 'Tahun', car.year.toString()),
                    _SpecItem(Icons.people, 'Kapasitas', '${car.seats} Orang'),
                    _SpecItem(Icons.settings, 'Transmisi', car.transmission),
                    _SpecItem(Icons.local_gas_station, 'BBM', car.fuelType),
                    if (car.plateNumber != null)
                      _SpecItem(Icons.confirmation_number, 'Plat', car.plateNumber!),
                  ],
                ),

                // Deskripsi
                if (car.description != null && car.description!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('Deskripsi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(car.description!,
                    style: const TextStyle(color: AppTheme.textSecondary,
                        height: 1.6, fontSize: 14)),
                ],

                const SizedBox(height: 100),
              ]),
            ),
          ),
        ),
      ]),

      // Tombol pesan
      bottomNavigationBar: car.available
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => BookingFormScreen(car: car))),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: const Text('Pesan Sekarang'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52)),
                ),
              ))
          : null,
    );
  }

  Widget _placeholder() => Container(color: const Color(0xFFEFF6FF),
    child: const Center(child: Icon(Icons.directions_car_outlined,
        size: 80, color: Color(0xFFBFDBFE))));
}

class _SpecItem extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _SpecItem(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTheme.divider)),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 12,
            fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
      ])),
    ]),
  );
}