import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../config/app_theme.dart';
import '../../../models/payment_model.dart';
import '../../../providers/payment_provider.dart';
import '../../../widgets/status_badge.dart';
import '../payment/payment_detail_screen.dart';   

class AdminPaymentScreen extends StatefulWidget {
  const AdminPaymentScreen({super.key});
  @override
  State<AdminPaymentScreen> createState() => _AdminPaymentScreenState();
}

class _AdminPaymentScreenState extends State<AdminPaymentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _tabs = ['Semua', 'Pending', 'Success', 'Failed'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentProvider>().loadAllPayments();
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
        title: const Text('Kelola Pembayaran'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: false,
          tabAlignment: TabAlignment.fill, 
          padding: const EdgeInsets.symmetric(horizontal: 16),
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), 
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Consumer<PaymentProvider>(
        builder: (_, pp, __) {
          if (pp.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (pp.error != null) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppTheme.error),
                const SizedBox(height: 12),
                Text(pp.error!,
                    style:
                        const TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(
                    onPressed: pp.loadAllPayments,
                    child: const Text('Coba Lagi')),
              ]),
            );
          }

return TabBarView(
            controller: _tab,
            children: _tabs.map((tab) {
              
              final list = tab == 'Semua'
                  ? pp.allPayments
                  : pp.allPayments.where((p) {
                      String expectedStatus = tab.toLowerCase();
                      
                      // FIX 2: Logika pencocokan string status ketat dari database MongoDB/Swagger
                      if (expectedStatus == 'pending') {
                        return p.status.toLowerCase() == 'pending' || p.status.toLowerCase() == 'unpaid';
                      } else if (expectedStatus == 'success') {
                        return p.status.toLowerCase() == 'success' || p.status.toLowerCase() == 'paid' || p.status.toLowerCase() == 'verified';
                      } else if (expectedStatus == 'failed') {
                        return p.status.toLowerCase() == 'failed' || p.status.toLowerCase() == 'rejected';
                      }

                      return p.status.toLowerCase() == expectedStatus;
                    }).toList();

              if (list.isEmpty) {
                return Center(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.payment_outlined,
                            size: 64, color: AppTheme.textHint),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada pembayaran${tab == 'Semua' ? '' : ' $tab'}',
                          style: const TextStyle(
                              color: AppTheme.textSecondary),
                        ),
                      ]),
                );
              }

              return RefreshIndicator(
                onRefresh: pp.loadAllPayments,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(), // Memaksa agar selalu bisa di-scroll
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _AdminPaymentCard(
                    payment: list[i],
                    onVerified: () => pp.loadAllPayments(),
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

class _AdminPaymentCard extends StatelessWidget {
  final PaymentModel payment;
  final VoidCallback onVerified;
  const _AdminPaymentCard(
      {required this.payment, required this.onVerified});

  @override
  Widget build(BuildContext context) {
    final fmtPrice = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final fmtDate = DateFormat('dd MMM yyyy', 'id_ID');

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PaymentDetailScreen(payment: payment, isAdmin: true),
        ),
      ).then((_) => onVerified()),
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
                // Header ID & Status
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ID: #${payment.id.length > 8 ? payment.id.substring(0, 8) : payment.id}',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w700),
                      ),
                      StatusBadge(payment.status),
                    ]),
                const SizedBox(height: 12),

                // Info Booking Utama
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_long,
                        color: AppTheme.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payment.booking?.car?.fullName ??
                                'Booking #${payment.bookingId.length > 8 ? payment.bookingId.substring(0, 8) : payment.bookingId}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700),
                          ),
                          if (payment.booking?.user != null)
                            Text(
                              'Pemesan: ${payment.booking!.user!.name}',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12),
                            ),
                        ]),
                  ),
                ]),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Divider(height: 1, color: AppTheme.divider),
                ),

                // FIX: TAMPILKAN DETAIL DATA TRANSFER MANUAL USER (Sesuai Swagger)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bank Pengirim: ${(payment.bankName ?? 'N/A').toUpperCase()} a/n ${payment.accountName ?? '-'}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'No. Rekening: ${payment.accountNumber ?? '-'}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ref / Transaksi ID: ${payment.transactionId ?? '-'}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.primaryLight, fontWeight: FontWeight.w700),
                    ),
                    if (payment.notes != null && payment.notes!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          'Catatan: "${payment.notes}"',
                          style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Method & Date Chips
                Row(children: [
                  _InfoChip(
                      icon: Icons.account_balance,
                      label: payment.method.toUpperCase().replaceAll('_', ' ')),
                  const SizedBox(width: 8),
                  if (payment.createdAt != null)
                    _InfoChip(
                        icon: Icons.calendar_today,
                        label: fmtDate.format(payment.createdAt!)),
                ]),

                const Divider(height: 24),

                // Jumlah Nominal & Tombol Verifikasi Cepat
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(fmtPrice.format(payment.amount),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                              fontSize: 16)),
                      // Tombol aksi cepat muncul jika status masih pending / paid awal
                      if (payment.status.toLowerCase() == 'pending' || payment.status.toLowerCase() == 'paid')
                        Row(children: [
                          _QuickVerifyBtn(
                            label: 'Tolak',
                            color: AppTheme.error,
                            onTap: () => _verify(context, false),
                          ),
                          const SizedBox(width: 8),
                          _QuickVerifyBtn(
                            label: 'Verifikasi',
                            color: AppTheme.success,
                            onTap: () => _verify(context, true),
                          ),
                        ]),
                    ]),
              ]),
        ),
      ),
    );
  }

  Future<void> _verify(BuildContext context, bool approved) async {
    final pp = context.read<PaymentProvider>();
    final ok = await pp.verifyPayment(payment.id, approved: approved);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? (approved ? 'Pembayaran diverifikasi' : 'Pembayaran ditolak')
            : (pp.error ?? 'Gagal')),
        backgroundColor: ok
            ? (approved ? AppTheme.success : AppTheme.error)
            : AppTheme.error,
      ));
      if (ok) onVerified();
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: AppTheme.textSecondary),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary)),
        ]),
      );
}

class _QuickVerifyBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickVerifyBtn(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ),
      );
}