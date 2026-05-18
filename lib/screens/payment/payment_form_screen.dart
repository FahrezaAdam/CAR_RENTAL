import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../providers/payment_provider.dart';

class PaymentFormScreen extends StatefulWidget {
  final BookingModel booking;
  const PaymentFormScreen({super.key, required this.booking});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  // Langsung kunci metode ke 'transfer_bank' sesuai spesifikasi Swagger API
  final String _selectedMethod = 'transfer_bank';
  
  // Controller untuk input data transfer manual
  final _bankNameCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _accountNameCtrl = TextEditingController();
  final _transactionIdCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _bankNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _accountNameCtrl.dispose();
    _transactionIdCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Validasi input wajib
    if (_bankNameCtrl.text.isEmpty ||
        _accountNumberCtrl.text.isEmpty ||
        _accountNameCtrl.text.isEmpty ||
        _transactionIdCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Harap lengkapi semua data transfer bank Anda'),
        backgroundColor: AppTheme.warning,
      ));
      return;
    }

    final pp = context.read<PaymentProvider>();
    
    final result = await pp.createPayment(
      bookingId: widget.booking.id,
      method: _selectedMethod,
      bankName: _bankNameCtrl.text,
      accountNumber: _accountNumberCtrl.text,
      accountName: _accountNameCtrl.text,
      transactionId: _transactionIdCtrl.text,
      notes: _notesCtrl.text,
    );

    if (!mounted) return;
    
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Pembayaran berhasil dikirim, menunggu verifikasi'),
        backgroundColor: AppTheme.success,
      ));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(pp.error ?? 'Gagal mengirim pembayaran'),
        backgroundColor: AppTheme.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmtPrice = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Form Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          
          // Summary Card (Detail Tagihan)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, Color(0xFF1E4D7B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Pembayaran',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(fmtPrice.format(widget.booking.totalPrice),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.directions_car_outlined,
                        color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      widget.booking.car?.fullName ??
                          'Booking #${widget.booking.id.length > 8 ? widget.booking.id.substring(0, 8) : widget.booking.id}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.access_time,
                        color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      '${widget.booking.durationDays} hari',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ]),
                ]),
          ),
          const SizedBox(height: 24),

          // Info Rekening Tujuan (Konstan Transfer Bank)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.info.withValues(alpha: 0.2)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.account_balance_outlined,
                        color: AppTheme.info, size: 18),
                    SizedBox(width: 8),
                    Text('Silakan Transfer ke Rekening Tujuan:',
                        style: TextStyle(
                            color: AppTheme.info,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ]),
                  const SizedBox(height: 12),
                  const _BankRow(label: 'Bank Tujuan', value: 'BCA'),
                  const _BankRow(label: 'No. Rekening', value: '1234567890'),
                  const _BankRow(label: 'Atas Nama', value: 'CV Rental Mobil'),
                ]),
          ),
          const SizedBox(height: 24),

          // Form Input Data Pengirim
          const Text('Konfirmasi Rekening Anda',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 12),
          
          _buildTextField(
              label: 'Nama Bank Anda (Contoh: Mandiri, BRI, BCA)',
              controller: _bankNameCtrl),
          _buildTextField(
              label: 'Nomor Rekening Anda',
              controller: _accountNumberCtrl,
              type: TextInputType.number),
          _buildTextField(
              label: 'Nama Pemilik Rekening (Sesuai Buku Tabungan)',
              controller: _accountNameCtrl),
          _buildTextField(
              label: 'Nomor Referensi / ID Transaksi Transfer',
              controller: _transactionIdCtrl),
          _buildTextField(
              label: 'Catatan Tambahan (Opsional)',
              controller: _notesCtrl),

          const SizedBox(height: 24),

          // Tombol Kirim
          Consumer<PaymentProvider>(
            builder: (_, pp, __) => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  backgroundColor: AppTheme.primary,
                ),
                onPressed: pp.isProcessing ? null : _submit,
                child: pp.isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Kirim Bukti Transfer', 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _buildTextField(
      {required String label,
      required TextEditingController controller,
      TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.divider)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.divider)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}

class _BankRow extends StatelessWidget {
  final String label, value;
  const _BankRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textPrimary)),
            ]),
      );
}