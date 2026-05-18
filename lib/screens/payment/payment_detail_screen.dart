import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/status_badge.dart';

class PaymentDetailScreen extends StatelessWidget {
  final PaymentModel payment;
  final bool isAdmin;
  const PaymentDetailScreen(
      {super.key, required this.payment, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    final fmtPrice = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final fmtDate = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Status card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10)
              ],
            ),
            child: Column(children: [
              StatusBadge(payment.status),
              const SizedBox(height: 16),
              Text(fmtPrice.format(payment.amount),
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary)),
              const SizedBox(height: 6),
              Text(
                'ID: #${payment.id.length > 12 ? payment.id.substring(0, 12) : payment.id}',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // Payment info
          _SectionCard(title: 'Informasi Pembayaran', children: [
            _DetailRow(label: 'Metode', value: payment.method),
            if (payment.paymentDate != null)
              _DetailRow(
                  label: 'Tanggal Bayar',
                  value: fmtDate.format(payment.paymentDate!)),
            if (payment.createdAt != null)
              _DetailRow(
                  label: 'Dibuat',
                  value: fmtDate.format(payment.createdAt!)),
          ]),
          const SizedBox(height: 16),

          // Booking info
          if (payment.booking != null) ...[
            _SectionCard(title: 'Informasi Booking', children: [
              if (payment.booking!.car != null)
                _DetailRow(
                    label: 'Mobil',
                    value: payment.booking!.car!.fullName),
              _DetailRow(
                  label: 'Durasi',
                  value: '${payment.booking!.durationDays} hari'),
              _DetailRow(
                  label: 'Status Booking',
                  value: payment.booking!.status.toUpperCase(),
                  isStatus: true),
              if (isAdmin && payment.booking!.user != null)
                _DetailRow(
                    label: 'Penyewa',
                    value: payment.booking!.user!.name),
            ]),
            const SizedBox(height: 16),
          ],

          // Proof image
          if (payment.proofImage != null &&
              payment.proofImage!.isNotEmpty) ...[
            const Text('Bukti Pembayaran',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                payment.proofImage!,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.broken_image_outlined,
                              size: 40, color: AppTheme.textHint),
                          SizedBox(height: 8),
                          Text('Gambar tidak dapat dimuat',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12)),
                        ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Admin verify buttons
          if (isAdmin && payment.status == 'paid') ...[
            const SizedBox(height: 8),
            Consumer<PaymentProvider>(
              builder: (_, pp, __) => Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: pp.isProcessing
                        ? null
                        : () => _verify(context, false),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.error,
                      side: const BorderSide(color: AppTheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pp.isProcessing
                        ? null
                        : () => _verify(context, true),
                    icon: pp.isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check, size: 18),
                    label: const Text('Verifikasi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),
          ],
        ]),
      ),
    );
  }

  Future<void> _verify(BuildContext context, bool approved) async {
    final pp = context.read<PaymentProvider>();
    final ok = await pp.verifyPayment(payment.id, approved: approved);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? (approved
                ? 'Pembayaran berhasil diverifikasi'
                : 'Pembayaran ditolak')
            : (pp.error ?? 'Gagal')),
        backgroundColor: ok
            ? (approved ? AppTheme.success : AppTheme.error)
            : AppTheme.error,
      ));
      if (ok) Navigator.pop(context, true);
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8)
              ],
            ),
            child: Column(children: children),
          ),
        ],
      );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final bool isStatus;
  const _DetailRow(
      {required this.label,
      required this.value,
      this.isStatus = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13)),
              isStatus
                  ? StatusBadge(value.toLowerCase())
                  : Text(value,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
      );
}