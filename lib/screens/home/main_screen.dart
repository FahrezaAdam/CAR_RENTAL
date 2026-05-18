import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/car_provider.dart';
import '../../../providers/booking_provider.dart';
import '../../../providers/payment_provider.dart';
import '../../../widgets/car_card.dart';
import '../car/car_list_screen.dart';             
import '../car/car_detail_screen.dart';           
import '../booking/booking_list_screen.dart';     
import '../admin/admin_booking_screen.dart';      
import '../admin/admin_payment_screen.dart';      
import '../auth/login_screen.dart';               
import '../admin/admin_car_screen.dart';
import '../payment/user_payment_screen.dart'; 

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<CarProvider>().loadCars(); // load cars untuk semua role
      if (auth.isAdmin) {
        context.read<BookingProvider>().loadAllBookings();
        context.read<PaymentProvider>().loadAllPayments();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final userPages = [
      const _HomeTab(),
      const CarListScreen(),
      const BookingListScreen(),
      const _ProfileTab(),
    ];

    final adminPages = [
      const _HomeTab(),
      const AdminCarScreen(),       
      const AdminBookingScreen(),
      const AdminPaymentScreen(),
      const _ProfileTab(),
    ];
    final pages = isAdmin ? adminPages : userPages;

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha:0.07),
              blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: AppTheme.textHint,
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
            unselectedLabelStyle: const TextStyle(fontSize: 11),
            items: isAdmin ? const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Beranda'),
              BottomNavigationBarItem(icon: Icon(Icons.directions_car_outlined), activeIcon: Icon(Icons.directions_car), label: 'Mobil'),              
              BottomNavigationBarItem(icon: Icon(Icons.book_outlined), activeIcon: Icon(Icons.book), label: 'Booking'),
              BottomNavigationBarItem(icon: Icon(Icons.payment_outlined), activeIcon: Icon(Icons.payment), label: 'Pembayaran'),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
            ] : const [
              BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
              BottomNavigationBarItem(icon: Icon(Icons.directions_car_outlined), activeIcon: Icon(Icons.directions_car), label: 'Mobil'),
              BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Booking'),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Home Tab ──────────────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final carProv = context.watch<CarProvider>();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        onRefresh: () async {
          if (isAdmin) {
            context.read<BookingProvider>().loadAllBookings();
            context.read<PaymentProvider>().loadAllPayments();
          } else {
            context.read<CarProvider>().loadCars();
          }
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primary, Color(0xFF1E4D7B)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(isAdmin ? 'Halo, Admin!' : 'Halo,',
                                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                                    Text(auth.user?.name ?? 'Pengguna',
                                        style: const TextStyle(color: Colors.white,
                                            fontSize: 20, fontWeight: FontWeight.w800)),
                                  ],
                                ),
                                const CircleAvatar(
                                    radius: 22, backgroundColor: Colors.white,
                                    child: Icon(Icons.person, color: AppTheme.primary, size: 24)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: isAdmin ? const _AdminStats() : const _QuickActions(),
                  ),
                ],
              ),
            ),

            if (!isAdmin) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Mobil Tersedia',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    Text('${carProv.filtered.length} mobil',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  ]),
                ),
              ),

              if (carProv.isLoading)
                const SliverToBoxAdapter(
                    child: Padding(padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator(color: AppTheme.primary))))
              else if (carProv.filtered.isEmpty)
                const SliverToBoxAdapter(
                    child: Padding(padding: EdgeInsets.all(40),
                        child: Center(child: Text('Tidak ada mobil tersedia',
                            style: TextStyle(color: AppTheme.textSecondary)))))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final car = carProv.filtered[i];
                        return CarCard(
                          car: car,
                          onTap: () => Navigator.push(ctx,
                              MaterialPageRoute(builder: (_) => CarDetailScreen(car: car))),
                        );
                      },
                      childCount: carProv.filtered.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12, mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                  ),
                ),
            ],

            if (isAdmin)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [AppTheme.primaryLight, AppTheme.primary]),
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Dashboard Admin',
                            style: TextStyle(color: Colors.white,
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('Kelola booking & pembayaran',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                      ])),
                      const Icon(Icons.admin_panel_settings,
                          color: Colors.white, size: 44),
                    ]),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: _ActionCard(icon: Icons.directions_car, label: 'Sewa\nMobil', color: AppTheme.primary, 
      onTap: () => context.findAncestorStateOfType<_MainScreenState>()?.setState(() => context.findAncestorStateOfType<_MainScreenState>()?._index = 1))),
    const SizedBox(width: 12),
    Expanded(child: _ActionCard(icon: Icons.receipt_long, label: 'Pesanan\nSaya', color: AppTheme.accent, 
      onTap: () => context.findAncestorStateOfType<_MainScreenState>()?.setState(() => context.findAncestorStateOfType<_MainScreenState>()?._index = 2))),
    const SizedBox(width: 12),
    Expanded(child: _ActionCard(icon: Icons.payment, label: 'Bayar', color: AppTheme.success, 
      onTap: () => context.findAncestorStateOfType<_MainScreenState>()?.setState(() => context.findAncestorStateOfType<_MainScreenState>()?._index = 2))),
  ]);
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.06),
            blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: color.withValues(alpha:0.12), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 22)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary), textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _AdminStats extends StatelessWidget {
  const _AdminStats();
  
  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();
    final pp = context.watch<PaymentProvider>();

    final totalBooking = bp.allBookings.length.toString();
    final totalPayment = pp.allPayments.length.toString();
    final pendingBooking = bp.allBookings
        .where((b) => b.status.toLowerCase() == 'pending')
        .length
        .toString();

    return Row(children: [
      Expanded(child: _StatCard(icon: Icons.book, label: 'Booking', value: totalBooking, color: AppTheme.primary)),
      const SizedBox(width: 12),
      Expanded(child: _StatCard(icon: Icons.payment, label: 'Pembayaran', value: totalPayment, color: AppTheme.success)),
      const SizedBox(width: 12),
      Expanded(child: _StatCard(icon: Icons.pending_actions, label: 'Pending', value: pendingBooking, color: AppTheme.warning)),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 10, offset: const Offset(0, 4))]),
    child: Column(children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 6),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      ),
      const SizedBox(height: 2),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
            textAlign: TextAlign.center),
      ),
    ]),
  );
}

// ── Profile Tab ───────────────────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  Future<void> _showLogoutDialog(BuildContext context, AuthProvider auth) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await auth.logout();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, Color(0xFF1E4D7B)],
                begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: SafeArea(bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(children: [
                  const CircleAvatar(radius: 40, backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: AppTheme.primary, size: 44)),
                  const SizedBox(height: 12),
                  Text(user?.name ?? '-',
                    style: const TextStyle(color: Colors.white,
                        fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(user?.email ?? '',
                    style: TextStyle(color: Colors.white.withValues(alpha:0.8), fontSize: 13)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha:0.2),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(auth.isAdmin ? 'Administrator' : 'Pengguna',
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ]),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              _MenuItem(icon: Icons.person_outline, label: 'Informasi Profil', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileInfoScreen()));
              }),
              const SizedBox(height: 10),
              _MenuItem(icon: Icons.receipt_long_outlined, label: 'Riwayat Booking', onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => 
                    auth.isAdmin ? const AdminBookingScreen() : const BookingListScreen()));
              }),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showLogoutDialog(context, auth),
                  icon: const Icon(Icons.logout, color: AppTheme.error),
                  label: const Text('Keluar', style: TextStyle(color: AppTheme.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                )),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.04), blurRadius: 8)]),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha:0.08),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: AppTheme.primary, size: 20)),
              const SizedBox(width: 14),
              Expanded(child: Text(label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary))),
              const Icon(Icons.chevron_right, color: AppTheme.textHint),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Halaman Informasi Profil ───────────────────────────────────────────
class ProfileInfoScreen extends StatelessWidget {
  const ProfileInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Profil'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: const Icon(Icons.person, size: 50, color: AppTheme.primary),
            ),
          ),
          const SizedBox(height: 32),
          
          _buildInfoTile('Nama Lengkap', user?.name ?? '-'),
          const SizedBox(height: 16),
          _buildInfoTile('Alamat Email', user?.email ?? '-'),
          const SizedBox(height: 16),
          _buildInfoTile('Peran Akun', auth.isAdmin ? 'Administrator' : 'Pengguna'),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}