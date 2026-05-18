import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/car_model.dart';
import '../../models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/app_button.dart';
import '../payment/payment_form_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final CarModel car;
  const BookingFormScreen({super.key, required this.car});
  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  DateTime? _startDate, _endDate;
  final _notesCtrl = TextEditingController();

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }

  int get _days => (_startDate != null && _endDate != null)
      ? _endDate!.difference(_startDate!).inDays.clamp(1, 9999) : 0;

  double get _total => _days * widget.car.pricePerDay;

  String _fmt(double v) => NumberFormat.currency(
      locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(v);

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final first = isStart ? now
        : (_startDate?.add(const Duration(days: 1)) ?? now.add(const Duration(days: 1)));
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? first);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary)),
        child: child!),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && !_endDate!.isAfter(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pilih tanggal sewa terlebih dahulu'),
          backgroundColor: AppTheme.warning));
      return;
    }

    final bp = context.read<BookingProvider>();
    final booking = await bp.createBooking(
      carId: widget.car.id,
      startDate: _startDate!,
      endDate: _endDate!,
      notes: _notesCtrl.text.trim(),
    );

    if (!mounted) return;
    if (booking != null) {
      _showSuccess(booking);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(bp.error ?? 'Gagal membuat booking'),
          backgroundColor: AppTheme.error));
    }
  }

  void _showSuccess(BookingModel booking) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha:0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle, color: AppTheme.success, size: 40)),
          const SizedBox(height: 16),
          const Text('Booking Berhasil!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Lanjutkan ke pembayaran untuk konfirmasi pesanan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ]),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('Nanti')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(
                  builder: (_) => PaymentFormScreen(booking: booking)));
            },
            child: const Text('Bayar Sekarang')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Pesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Ringkasan mobil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.05), blurRadius: 10)]),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: widget.car.displayImage.isNotEmpty
                  ? Image.network(widget.car.displayImage,
                      width: 80, height: 70, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imgPlaceholder())
                  : _imgPlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.car.fullName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(widget.car.type,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                Text(_fmt(widget.car.pricePerDay),
                  style: const TextStyle(color: AppTheme.primary,
                      fontWeight: FontWeight.w800, fontSize: 14)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          // Pilih tanggal
          const Text('Tanggal Sewa',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _DatePicker(
              label: 'Mulai', date: _startDate,
              onTap: () => _pickDate(true))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.divider, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward, size: 16,
                    color: AppTheme.textSecondary))),
            Expanded(child: _DatePicker(
              label: 'Selesai', date: _endDate,
              onTap: () => _pickDate(false))),
          ]),

          // Info durasi
          if (_days > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha:0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primary.withValues(alpha:0.2))),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Text('$_days hari sewa',
                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600)),
                ]),
                Text(_fmt(_total),
                  style: const TextStyle(color: AppTheme.primary,
                      fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
            ),
          ],
          const SizedBox(height: 24),

          // Catatan
          const Text('Catatan (opsional)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
                hintText: 'Tambahkan catatan untuk pesanan...')),
          const SizedBox(height: 28),

          // Rincian biaya
          if (_days > 0) _BillCard(
            days: _days,
            pricePerDay: widget.car.pricePerDay,
            total: _total, fmt: _fmt),
          const SizedBox(height: 20),

          Consumer<BookingProvider>(
            builder: (_, bp, __) => AppButton(
              label: 'Konfirmasi Pesanan',
              icon: Icons.check_circle_outline,
              onPressed: _submit,
              isLoading: bp.isCreating,
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
    width: 80, height: 70, color: const Color(0xFFEFF6FF),
    child: const Icon(Icons.directions_car_outlined,
        color: Color(0xFFBFDBFE), size: 36));
}

class _DatePicker extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _DatePicker({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: date != null ? AppTheme.primary.withValues(alpha:0.06) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: date != null ? AppTheme.primary.withValues(alpha:0.4) : AppTheme.divider,
          width: date != null ? 1.5 : 1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        const SizedBox(height: 4),
        Text(
          date != null ? DateFormat('dd MMM yyyy').format(date!) : 'Pilih tanggal',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: date != null ? AppTheme.primary : AppTheme.textHint)),
      ]),
    ),
  );
}

class _BillCard extends StatelessWidget {
  final int days;
  final double pricePerDay, total;
  final String Function(double) fmt;
  const _BillCard({required this.days, required this.pricePerDay,
      required this.total, required this.fmt});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.05), blurRadius: 8)]),
    child: Column(children: [
      const Text('Rincian Biaya',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      _row('Harga per hari', fmt(pricePerDay)),
      _row('Durasi', '$days hari'),
      const Divider(height: 20),
      _row('Total', fmt(total), bold: true, color: AppTheme.primary),
    ]),
  );

  Widget _row(String label, String value, {bool bold = false, Color? color}) =>
    Padding(padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(
          color: AppTheme.textSecondary, fontWeight: bold ? FontWeight.w600 : FontWeight.normal)),
        Text(value, style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: color ?? AppTheme.textPrimary, fontSize: bold ? 16 : 14)),
      ]));
}