import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/status_badge.dart';
import 'booking_detail_screen.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});
  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _tabs = ['Semua', 'Pending', 'Confirmed', 'Active', 'Completed'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadMyBookings();
    });
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start, // Mencegah tampilan tab asimetris
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (_, bp, __) {
          if (bp.isLoading) return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary));

          return TabBarView(
            controller: _tab,
            children: _tabs.map((tab) {
              final list = tab == 'Semua' ? bp.myBookings
                  : bp.myBookings.where(
                      (b) => b.status.toLowerCase() == tab.toLowerCase()).toList();

              if (list.isEmpty) return Center(child: Column(
                mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.receipt_long_outlined,
                    size: 64, color: AppTheme.textHint),
                const SizedBox(height: 12),
                Text('Belum ada pesanan${tab == 'Semua' ? '' : ' $tab'}',
                    style: const TextStyle(color: AppTheme.textSecondary)),
              ]));

              return RefreshIndicator(
                onRefresh: bp.loadMyBookings,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(), // Memaksa agar selalu bisa di-scroll
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => BookingCard(
                      booking: list[i], isAdmin: false),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// ── Booking Card (dipakai user & admin) ───────────────────────────────────────
class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isAdmin;
  const BookingCard({super.key, required this.booking, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy', 'id_ID');
    final fmtPrice = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => BookingDetailScreen(
              booking: booking, isAdmin: isAdmin))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha:0.05), blurRadius: 8)]),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('#${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600)),
              StatusBadge(booking.status),
            ]),
            const SizedBox(height: 12),

            if (booking.car != null)
              Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10),
                  child: booking.car!.displayImage.isNotEmpty
                    ? Image.network(booking.car!.displayImage,
                        width: 60, height: 50, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imgPlaceholder())
                    : _imgPlaceholder()),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(booking.car!.fullName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('${fmt.format(booking.startDate)} - ${fmt.format(booking.endDate)}',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ])),
              ])
            else
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Booking #${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${fmt.format(booking.startDate)} - ${fmt.format(booking.endDate)}',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ]),

            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [
                const Icon(Icons.access_time, size: 13, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text('${booking.durationDays} hari',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ]),
              Text(fmtPrice.format(booking.totalPrice),
                style: const TextStyle(fontWeight: FontWeight.w800,
                    color: AppTheme.primary, fontSize: 15)),
            ]),

            if (isAdmin && booking.user != null) ...[
              const Divider(height: 16),
              Row(children: [
                const Icon(Icons.person_outline, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(booking.user!.name,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
    width: 60, height: 50, color: const Color(0xFFEFF6FF),
    child: const Icon(Icons.directions_car_outlined,
        color: Color(0xFFBFDBFE), size: 28));
}