import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/car_model.dart';
import '../../providers/car_provider.dart';
import '../../widgets/app_button.dart';
import 'admin_car_form_screen.dart';

class AdminCarScreen extends StatefulWidget {
  const AdminCarScreen({super.key});
  @override
  State<AdminCarScreen> createState() => _AdminCarScreenState();
}

class _AdminCarScreenState extends State<AdminCarScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarProvider>().loadCars();
    });
  }

  void _confirmDelete(BuildContext context, CarModel car) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Mobil?'),
        content: Text('Yakin ingin menghapus ${car.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok =
                  await context.read<CarProvider>().deleteCar(car.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? '${car.fullName} berhasil dihapus'
                      : 'Gagal menghapus mobil'),
                  backgroundColor:
                      ok ? AppTheme.success : AppTheme.error,
                ));
              }
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Hapus')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Mobil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<CarProvider>().loadCars()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AdminCarFormScreen()),
        ).then((_) => context.read<CarProvider>().loadCars()),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Mobil',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Consumer<CarProvider>(
        builder: (_, cp, __) {
          if (cp.isLoading) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppTheme.primary));
          }

          if (cp.error != null) {
            return Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppTheme.error),
                  const SizedBox(height: 12),
                  Text(cp.error!,
                      style: const TextStyle(
                          color: AppTheme.textSecondary),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  AppButton(
                      label: 'Coba Lagi',
                      onPressed: cp.loadCars,
                      width: 160),
                ]));
          }

          if (cp.cars.isEmpty) {
            return Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  const Icon(Icons.directions_car_outlined,
                      size: 64, color: AppTheme.textHint),
                  const SizedBox(height: 12),
                  const Text('Belum ada mobil',
                      style:
                          TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Tambah Mobil',
                    width: 180,
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const AdminCarFormScreen())),
                  ),
                ]));
          }

          return RefreshIndicator(
            onRefresh: cp.loadCars,
            child: ListView.builder(
              padding:
                  const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: cp.cars.length,
              itemBuilder: (_, i) {
                final car = cp.cars[i];
                return _CarTile(
                  car: car,
                  onEdit: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            AdminCarFormScreen(car: car)),
                  ).then(
                      (_) => context.read<CarProvider>().loadCars()),
                  onDelete: () => _confirmDelete(context, car),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ── Car Tile ──────────────────────────────────────────────────────────────────
class _CarTile extends StatelessWidget {
  final CarModel car;
  final VoidCallback onEdit, onDelete;
  const _CarTile(
      {required this.car,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8)
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          // Gambar
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: car.displayImage.isNotEmpty
                ? Image.network(
                    car.displayImage,
                    width: 76, height: 64, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : _placeholder(),
          ),
          const SizedBox(width: 14),

          // Info
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(car.fullName,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 5),
                Row(children: [
                  Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(car.type,
                          style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600))),
                  const SizedBox(width: 8),
                  Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                          color: car.available
                              ? AppTheme.success
                              : AppTheme.error,
                          shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(
                      car.available
                          ? 'Tersedia'
                          : 'Tidak Tersedia',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: car.available
                              ? AppTheme.success
                              : AppTheme.error)),
                ]),
                const SizedBox(height: 4),
                Text('Rp ${_fmtPrice(car.pricePerDay)}/hari',
                    style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ])),

          // Tombol aksi
          Column(children: [
            IconButton(
                icon: const Icon(Icons.edit_outlined,
                    color: AppTheme.primaryLight, size: 22),
                tooltip: 'Edit',
                onPressed: onEdit),
            IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.error, size: 22),
                tooltip: 'Hapus',
                onPressed: onDelete),
          ]),
        ]),
      ),
    );
  }

  String _fmtPrice(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Widget _placeholder() => Container(
      width: 76,
      height: 64,
      color: const Color(0xFFEFF6FF),
      child: const Icon(Icons.directions_car_outlined,
          color: Color(0xFFBFDBFE), size: 34));
}