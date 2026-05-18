import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_theme.dart';
import '../../../models/booking_model.dart';
import '../../../providers/booking_provider.dart';
import '../../../widgets/status_badge.dart';
import '../booking/booking_detail_screen.dart';   

class AdminBookingScreen extends StatefulWidget {
  const AdminBookingScreen({super.key});
  @override
  State<AdminBookingScreen> createState() => _AdminBookingScreenState();
}

class _AdminBookingScreenState extends State<AdminBookingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  
  final _tabs = ['Semua', 'Pending', 'Confirmed', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadAllBookings();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Booking'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start, 
          padding: const EdgeInsets.symmetric(horizontal: 16),
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (_, bp, __) {
          if (bp.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (bp.error != null) {
            return Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
                const SizedBox(height: 12),
                Text(bp.error!,
                    style: const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(
                    onPressed: bp.loadAllBookings,
                    child: const Text('Coba Lagi')),
              ],
            ));
          }

          return TabBarView(
            controller: _tab,
            children: _tabs.map((tab) {
              final list = tab == 'Semua'
                  ? bp.allBookings
                  : bp.allBookings
                      .where((b) =>
                          b.status.toLowerCase() == tab.toLowerCase())
                      .toList();

              if (list.isEmpty) {
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.receipt_long_outlined,
                        size: 64, color: AppTheme.textHint),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada booking${tab == 'Semua' ? '' : ' $tab'}',
                      style:
                          const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ]),
                );
              }

              return RefreshIndicator(
                onRefresh: bp.loadAllBookings,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(), 
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _AdminBookingCard(
                    booking: list[i],
                    onStatusChanged: () => bp.loadAllBookings(),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onStatusChanged;
  const _AdminBookingCard(
      {required this.booking, required this.onStatusChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingDetailScreen(
              booking: booking, isAdmin: true),
        ),
      ).then((_) => onStatusChanged()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8)
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // FIX: Pengamanan String ID agar tidak crash
                      Text(
                        '#${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600),
                      ),
                      StatusBadge(booking.status),
                    ]),
                const SizedBox(height: 12),

                // Car info
                if (booking.car != null)
                  Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: booking.car!.displayImage.isNotEmpty
                          ? Image.network(
                              booking.car!.displayImage,
                              width: 60,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _imgPlaceholder(),
                            )
                          : _imgPlaceholder(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(booking.car!.fullName,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              '${booking.durationDays} hari',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12),
                            ),
                          ]),
                    ),
                  ])
                else
                  // FIX: Pengamanan String ID agar tidak crash di blok fallback
                  Text(
                    'Booking #${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),

                const Divider(height: 20),

                // User & price
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (booking.user != null)
                        Row(children: [
                          const Icon(Icons.person_outline,
                              size: 14,
                              color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text(booking.user!.name,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                        ])
                      else
                        const SizedBox(),
                      Text(
                        'Rp ${_fmt(booking.totalPrice)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                            fontSize: 15),
                      ),
                    ]),

                // ─── ALUR BARU: HANYA BISA CANCEL JIKA PENDING ───
                if (booking.status == 'pending') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Batalkan (Belum Dibayar)'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: const BorderSide(color: AppTheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Batalkan Pesanan?'),
                            content: const Text('Yakin ingin membatalkan pesanan yang belum dibayar ini?'),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tidak')),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
                                child: const Text('Ya, Batalkan'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true && context.mounted) {
                          final bp = context.read<BookingProvider>();
                          final ok = await bp.cancelBooking(booking.id);
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pesanan berhasil dibatalkan'), backgroundColor: AppTheme.success)
                            );
                            onStatusChanged(); // Refresh UI
                          }
                        }
                      },
                    ),
                  ),
                ],
              ]),
        ),
      ),
    );
  }

  String _fmt(double v) {
    return v.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  Widget _imgPlaceholder() => Container(
      width: 60,
      height: 50,
      color: const Color(0xFFEFF6FF),
      child: const Icon(Icons.directions_car_outlined,
          color: Color(0xFFBFDBFE), size: 28));
}