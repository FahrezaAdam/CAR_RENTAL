import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/car_provider.dart';
import '../../widgets/car_card.dart';
import 'car_detail_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});
  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final _searchCtrl = TextEditingController();
  final _types = ['', 'SUV', 'Sedan', 'MPV', 'Hatchback', 'Pickup'];
  String _selectedType = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarProvider>().loadCars();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Pilih Mobil')),
      body: Column(children: [

        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => context.read<CarProvider>().setSearch(v),
            decoration: InputDecoration(
              hintText: 'Cari mobil atau merek...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        context.read<CarProvider>().setSearch('');
                      })
                  : null),
          ),
        ),

        // Filter chips
        SizedBox(
          height: 42,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: _types.length,
            itemBuilder: (_, i) {
              final type = _types[i];
              final label = type.isEmpty ? 'Semua' : type;
              final selected = _selectedType == type;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedType = type);
                    context.read<CarProvider>().setType(type);
                  },
                  selectedColor: AppTheme.primary.withOpacity(0.15),
                  checkmarkColor: AppTheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? AppTheme.primary : AppTheme.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12),
                  side: BorderSide(
                    color: selected ? AppTheme.primary : AppTheme.divider),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Grid
        Expanded(
          child: Consumer<CarProvider>(
            builder: (_, cp, __) {
              if (cp.isLoading) return const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary));

              if (cp.error != null) return Center(child: Column(
                mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
                  const SizedBox(height: 12),
                  Text(cp.error!, style: const TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: cp.loadCars, child: const Text('Coba Lagi')),
                ]));

              if (cp.filtered.isEmpty) return const Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.directions_car_outlined, size: 64,
                      color: AppTheme.textHint),
                  SizedBox(height: 12),
                  Text('Tidak ada mobil ditemukan',
                      style: TextStyle(color: AppTheme.textSecondary)),
                ]));

              return RefreshIndicator(
                onRefresh: cp.loadCars,
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 0.75),
                  itemCount: cp.filtered.length,
                  itemBuilder: (ctx, i) {
                    final car = cp.filtered[i];
                    return CarCard(
                      car: car,
                      onTap: () => Navigator.push(ctx,
                          MaterialPageRoute(
                              builder: (_) => CarDetailScreen(car: car))),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}