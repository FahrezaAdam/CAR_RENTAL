import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/car_model.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/app_button.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car; // Jika null = Tambah Mobil, jika ada = Edit Mobil
  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl, _brandCtrl, _typeCtrl, _yearCtrl,
      _priceCtrl, _seatsCtrl, _transCtrl, _fuelCtrl, _plateCtrl, _descCtrl;
  
  bool _isAvailable = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _brandCtrl = TextEditingController(text: c?.brand ?? '');
    _typeCtrl = TextEditingController(text: c?.type ?? '');
    _yearCtrl = TextEditingController(text: c?.year.toString() ?? '');
    _priceCtrl = TextEditingController(text: c?.pricePerDay.toStringAsFixed(0) ?? '');
    _seatsCtrl = TextEditingController(text: c?.seats.toString() ?? '');
    _transCtrl = TextEditingController(text: c?.transmission ?? 'Otomatis');
    _fuelCtrl = TextEditingController(text: c?.fuelType ?? 'Bensin');
    _plateCtrl = TextEditingController(text: c?.plateNumber ?? '');
    _descCtrl = TextEditingController(text: c?.description ?? '');
    _isAvailable = c?.available ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _brandCtrl.dispose(); _typeCtrl.dispose();
    _yearCtrl.dispose(); _priceCtrl.dispose(); _seatsCtrl.dispose();
    _transCtrl.dispose(); _fuelCtrl.dispose(); _plateCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _saveData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // TODO: Hubungkan ke CarProvider / CarService untuk simpan ke database
    await Future.delayed(const Duration(seconds: 2)); // Simulasi loading API

    if (!mounted) return;
    setState(() => _isLoading = false);
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Data mobil berhasil disimpan!'),
      backgroundColor: AppTheme.success,
    ));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.car != null;
    
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: Text(isEdit ? 'Edit Data Mobil' : 'Tambah Mobil Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Utama
              const Text('Informasi Utama', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _brandCtrl, label: 'Merek (Misal: Toyota)',
                prefixIcon: Icons.directions_car_outlined,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _nameCtrl, label: 'Nama Mobil (Misal: Avanza)',
                prefixIcon: Icons.directions_car,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              
              // Kategori & Harga
              Row(children: [
                Expanded(child: CustomTextField(
                  controller: _typeCtrl, label: 'Tipe (SUV/MPV)',
                  prefixIcon: Icons.category_outlined,
                  validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                )),
                const SizedBox(width: 16),
                Expanded(child: CustomTextField(
                  controller: _yearCtrl, label: 'Tahun',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.calendar_today,
                  validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                )),
              ]),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _priceCtrl, label: 'Harga Sewa / Hari (Rp)',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.attach_money,
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(),
              ),

              // Spesifikasi
              const Text('Spesifikasi Kendaraan', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: CustomTextField(
                  controller: _seatsCtrl, label: 'Kapasitas (Kursi)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.people_outline,
                )),
                const SizedBox(width: 16),
                Expanded(child: CustomTextField(
                  controller: _transCtrl, label: 'Transmisi',
                  prefixIcon: Icons.settings_outlined,
                )),
              ]),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _fuelCtrl, label: 'Bahan Bakar',
                prefixIcon: Icons.local_gas_station_outlined,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _plateCtrl, label: 'Plat Nomor',
                prefixIcon: Icons.confirmation_number_outlined,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descCtrl, label: 'Deskripsi',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              
              // Status
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: SwitchListTile(
                  title: const Text('Status Ketersediaan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text(_isAvailable ? 'Tersedia untuk disewa' : 'Sedang tidak tersedia',
                      style: const TextStyle(fontSize: 12)),
                  value: _isAvailable,
                  activeColor: AppTheme.success,
                  onChanged: (v) => setState(() => _isAvailable = v),
                ),
              ),
              
              const SizedBox(height: 32),
              AppButton(
                label: 'Simpan Data',
                icon: Icons.save_outlined,
                isLoading: _isLoading,
                onPressed: _saveData,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}