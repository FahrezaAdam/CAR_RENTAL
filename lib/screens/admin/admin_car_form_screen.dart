import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/car_model.dart';
import '../../providers/car_provider.dart';
import '../../widgets/app_button.dart';

class AdminCarFormScreen extends StatefulWidget {
  final CarModel? car;
  const AdminCarFormScreen({super.key, this.car});
  @override
  State<AdminCarFormScreen> createState() => _AdminCarFormScreenState();
}

class _AdminCarFormScreenState extends State<AdminCarFormScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _yearCtrl  = TextEditingController();
  final _seatsCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _imageCtrl = TextEditingController();

  String _type         = 'SUV';
  String _transmission = 'Automatic';
  String _fuelType     = 'Bensin';
  bool   _available    = true;

  final _types         = ['SUV', 'Sedan', 'MPV', 'Hatchback', 'Pickup', 'Bus'];
  final _transmissions = ['Automatic', 'Manual'];
  final _fuelTypes     = ['Bensin', 'Solar', 'Listrik', 'Hybrid'];

  bool get _isEdit => widget.car != null;

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    if (c != null) {
      _nameCtrl.text  = c.name;
      _brandCtrl.text = c.brand;
      _priceCtrl.text = c.pricePerDay.toStringAsFixed(0);
      _yearCtrl.text  = c.year.toString();
      _seatsCtrl.text = c.seats.toString();
      _plateCtrl.text = c.plateNumber ?? '';
      _descCtrl.text  = c.description ?? '';
      _imageCtrl.text = c.images.isNotEmpty ? c.images.first : '';
      _type           = _types.contains(c.type) ? c.type : _types.first;
      _transmission   = _transmissions.contains(c.transmission)
          ? c.transmission : _transmissions.first;
      _fuelType       = _fuelTypes.contains(c.fuelType)
          ? c.fuelType : _fuelTypes.first;
      _available      = c.available;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _brandCtrl.dispose(); _priceCtrl.dispose();
    _yearCtrl.dispose(); _seatsCtrl.dispose(); _plateCtrl.dispose();
    _descCtrl.dispose(); _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = <String, dynamic>{
      'name':          _nameCtrl.text.trim(),
      'brand':         _brandCtrl.text.trim(),
      'type':          _type,
      'price_per_day': double.parse(_priceCtrl.text.trim()),
      'year':          int.parse(_yearCtrl.text.trim()),
      'seats':         int.parse(_seatsCtrl.text.trim()),
      'transmission':  _transmission,
      'fuel_type':     _fuelType,
      'available':     _available,
      if (_plateCtrl.text.trim().isNotEmpty)
        'plate_number': _plateCtrl.text.trim(),
      if (_descCtrl.text.trim().isNotEmpty)
        'description':  _descCtrl.text.trim(),
      if (_imageCtrl.text.trim().isNotEmpty)
        'images': [_imageCtrl.text.trim()],
    };

    final cp = context.read<CarProvider>();
    final ok = _isEdit
        ? await cp.updateCar(widget.car!.id, data)
        : await cp.createCar(data);

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit
            ? 'Mobil berhasil diperbarui'
            : 'Mobil berhasil ditambahkan'),
        backgroundColor: AppTheme.success));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(cp.error ?? 'Gagal menyimpan mobil'),
        backgroundColor: AppTheme.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEdit ? 'Edit Mobil' : 'Tambah Mobil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Header icon
              Center(child: Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryLight]),
                  borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.directions_car,
                    color: Colors.white, size: 32))),
              const SizedBox(height: 24),

              // ── Informasi Dasar ─────────────────────────────────────
              _sectionLabel('Informasi Dasar'),
              const SizedBox(height: 12),

              _field(ctrl: _brandCtrl, label: 'Merek',
                icon: Icons.business_outlined,
                hint: 'Toyota, Honda, Suzuki...',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Merek wajib diisi' : null),
              const SizedBox(height: 14),

              _field(ctrl: _nameCtrl, label: 'Nama Model',
                icon: Icons.directions_car_outlined,
                hint: 'Avanza, Brio, Ertiga...',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Nama wajib diisi' : null),
              const SizedBox(height: 14),

              _dropdown(label: 'Tipe Kendaraan',
                icon: Icons.category_outlined,
                value: _type, items: _types,
                onChanged: (v) => setState(() => _type = v!)),
              const SizedBox(height: 14),

              Row(children: [
                Expanded(child: _field(
                  ctrl: _yearCtrl, label: 'Tahun',
                  icon: Icons.calendar_today_outlined,
                  hint: '2022',
                  keyboardType: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Wajib diisi';
                    final y = int.tryParse(v);
                    if (y == null || y < 1990 ||
                        y > DateTime.now().year + 1) return 'Tidak valid';
                    return null;
                  })),
                const SizedBox(width: 12),
                Expanded(child: _field(
                  ctrl: _seatsCtrl, label: 'Kursi',
                  icon: Icons.people_outline,
                  hint: '7',
                  keyboardType: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Wajib diisi';
                    final s = int.tryParse(v);
                    if (s == null || s < 1 || s > 50) return 'Tidak valid';
                    return null;
                  })),
              ]),
              const SizedBox(height: 24),

              // ── Spesifikasi ─────────────────────────────────────────
              _sectionLabel('Spesifikasi'),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(child: _dropdown(
                  label: 'Transmisi',
                  icon: Icons.settings_outlined,
                  value: _transmission, items: _transmissions,
                  onChanged: (v) => setState(() => _transmission = v!))),
                const SizedBox(width: 12),
                Expanded(child: _dropdown(
                  label: 'Bahan Bakar',
                  icon: Icons.local_gas_station_outlined,
                  value: _fuelType, items: _fuelTypes,
                  onChanged: (v) => setState(() => _fuelType = v!))),
              ]),
              const SizedBox(height: 14),

              _field(ctrl: _plateCtrl,
                label: 'Nomor Plat (opsional)',
                icon: Icons.confirmation_number_outlined,
                hint: 'B 1234 ABC'),
              const SizedBox(height: 24),

              // ── Harga & Status ──────────────────────────────────────
              _sectionLabel('Harga & Status'),
              const SizedBox(height: 12),

              _field(ctrl: _priceCtrl,
                label: 'Harga per Hari (Rp)',
                icon: Icons.attach_money_outlined,
                hint: '300000',
                keyboardType: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Harga wajib diisi';
                  final p = double.tryParse(v);
                  if (p == null || p <= 0) return 'Harga tidak valid';
                  return null;
                }),
              const SizedBox(height: 14),

              // Toggle tersedia
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.divider)),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.check_circle_outline,
                        color: AppTheme.primary, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const Text('Status Ketersediaan',
                      style: TextStyle(fontWeight: FontWeight.w600,
                          fontSize: 14, color: AppTheme.textPrimary)),
                    Text(_available
                        ? 'Mobil tersedia untuk disewa'
                        : 'Mobil tidak tersedia',
                      style: TextStyle(fontSize: 12,
                        color: _available
                            ? AppTheme.success : AppTheme.error)),
                  ])),
                  Switch(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    activeColor: AppTheme.success),
                ]),
              ),
              const SizedBox(height: 24),

              // ── Foto & Deskripsi ────────────────────────────────────
              _sectionLabel('Foto & Deskripsi'),
              const SizedBox(height: 12),

              _field(ctrl: _imageCtrl,
                label: 'URL Foto (opsional)',
                icon: Icons.image_outlined,
                hint: 'https://example.com/car.jpg',
                onChanged: (_) => setState(() {})),

              // Preview gambar
              if (_imageCtrl.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _imageCtrl.text.trim(),
                    width: double.infinity, height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 56, color: const Color(0xFFEFF6FF),
                      child: const Center(
                        child: Text('URL gambar tidak valid',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12)))))),
              ],
              const SizedBox(height: 14),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  prefixIcon: Icon(Icons.description_outlined),
                  hintText: 'Tuliskan deskripsi singkat...',
                  alignLabelWithHint: true),
              ),
              const SizedBox(height: 32),

              Consumer<CarProvider>(
                builder: (_, cp, __) => AppButton(
                  label: _isEdit ? 'Simpan Perubahan' : 'Tambah Mobil',
                  icon: _isEdit
                      ? Icons.save_outlined
                      : Icons.add_circle_outline,
                  onPressed: _submit,
                  isLoading: cp.isSaving,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper widgets ──────────────────────────────────────────────────────────

  Widget _sectionLabel(String title) => Row(children: [
    Container(width: 4, height: 18,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(title, style: const TextStyle(
      fontSize: 15, fontWeight: FontWeight.w700,
      color: AppTheme.textPrimary)),
  ]);

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) =>
    TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon)),
      validator: validator,
    );

  Widget _dropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) =>
    DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon)),
      items: items.map((e) =>
          DropdownMenuItem(value: e, child: Text(e))).toList(),
    );
}