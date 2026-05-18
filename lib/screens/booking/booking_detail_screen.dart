import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/app_button.dart';
import '../payment/payment_form_screen.dart';

class BookingDetailScreen extends StatelessWidget {
  final BookingModel booking;
  final bool isAdmin;
  const BookingDetailScreen(
      {super.key, required this.booking, required this.isAdmin});

  String _fmt(double v) => NumberFormat.currency(
      locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(v);
  String _fmtDate(DateTime d) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(d);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryLight]),
              borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                // PERBAIKAN 1: Cegah error jika ID dari backend ternyata kosong
                Text('ID: #${booking.id.isEmpty ? 'PROSES' : (booking.id.length > 10 ? booking.id.substring(0, 10) : booking.id)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                StatusBadge(booking.status),
              ]),
              const SizedBox(height: 12),
              
              // PERBAIKAN 2: Berikan fallback jika data mobil dari API tidak disertakan
              if (booking.car != null) ...[
                Text(booking.car!.fullName,
                  style: const TextStyle(color: Colors.white,
                      fontSize: 20, fontWeight: FontWeight.w800)),
                Text(booking.car!.type,
                  style: const TextStyle(color: Colors.white70)),
              ] else ...[
                const Text('Memproses Data...',
                  style: TextStyle(color: Colors.white,
                      fontSize: 20, fontWeight: FontWeight.w800)),
                const Text('Menunggu sinkronisasi server',
                  style: TextStyle(color: Colors.white70)),
              ],
              
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _dateBox('Mulai', booking.startDate),
                Container(width: 40, height: 1, color: Colors.white30),
                _dateBox('Selesai', booking.endDate),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // Info detail
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              _infoRow(Icons.access_time, 'Durasi', '${booking.durationDays} hari'),
              _infoRow(Icons.attach_money, 'Total Biaya', _fmt(booking.totalPrice),
                  valueColor: AppTheme.primary),
              if (booking.user != null)
                _infoRow(Icons.person, 'Pemesan', booking.user!.name),
              if (booking.notes != null && booking.notes!.isNotEmpty)
                _infoRow(Icons.note_outlined, 'Catatan', booking.notes!),
              if (booking.createdAt != null)
                _infoRow(Icons.calendar_today, 'Dipesan', _fmtDate(booking.createdAt!)),
            ]),
          ),
          const SizedBox(height: 20),

          // ─── AKSI USER ───
          if (!isAdmin && booking.status == 'pending') ...[
            AppButton(
              label: 'Bayar Sekarang',
              icon: Icons.payment,
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => PaymentFormScreen(booking: booking))),
            ),
            const SizedBox(height: 12),
            Consumer<BookingProvider>(
              builder: (_, bp, __) => AppButton(
                label: 'Batalkan Pesanan',
                outlined: true, color: AppTheme.error,
                onPressed: () => _confirmCancel(context, bp),
              ),
            ),
          ],

          // ─── AKSI ADMIN (Alur Baru: Pantau & Batal Jika Belum Dibayar) ───
          if (isAdmin) ...[
            // 1. Tampilkan pesan status pantauan jika pesanan sudah terbayar atau proses
            if (booking.status != 'pending' && booking.status != 'cancelled')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppTheme.success, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Booking ini dalam status ${booking.status.toUpperCase()}.\nMenunggu konfirmasi pembayaran.',
                        style: const TextStyle(color: AppTheme.success, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),

            // 2. Jika masih pending, Admin hanya punya pilihan untuk membatalkan pesanan
            if (booking.status == 'pending')
              Consumer<BookingProvider>(
                builder: (_, bp, __) => AppButton(
                  label: 'Batalkan Pesanan (Belum Dibayar)',
                  icon: Icons.cancel_outlined,
                  outlined: true, 
                  color: AppTheme.error,
                  onPressed: () => _confirmCancel(context, bp),
                ),
              ),
          ],
        ]),
      ),
    );
  }

  void _confirmCancel(BuildContext context, BookingProvider bp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Batalkan Pesanan?'),
        content: const Text('Yakin ingin membatalkan pesanan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Tidak')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await bp.cancelBooking(booking.id);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Pesanan dibatalkan'),
                    backgroundColor: AppTheme.success));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Ya, Batalkan')),
        ],
      ),
    );
  }

  Widget _dateBox(String label, DateTime date) => Column(children: [
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
    const SizedBox(height: 4),
    Text(DateFormat('dd MMM').format(date),
      style: const TextStyle(color: Colors.white,
          fontWeight: FontWeight.w700, fontSize: 16)),
    Text(DateFormat('yyyy').format(date),
      style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]);

  Widget _infoRow(IconData icon, String label, String value,
      {Color? valueColor}) =>
    Padding(padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha:0.08),
            borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 16, color: AppTheme.primary)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
              color: valueColor ?? AppTheme.textPrimary)),
        ])),
      ]));
}