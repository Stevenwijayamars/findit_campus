import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/report_model.dart';
import '../providers/auth_provider.dart';
import '../providers/report_provider.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class ReportFormScreen extends StatefulWidget {
  final String type;
  const ReportFormScreen({super.key, required this.type});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _location = TextEditingController();
  final _secret = TextEditingController();
  final _picker = ImagePicker();

  String? _category;
  String? _color;
  DateTime _date = DateTime.now();
  Uint8List? _imageBytes;
  bool _saving = false;

  bool get _isLost => widget.type == AppData.typeLost;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _location.dispose();
    _secret.dispose();
    super.dispose();
  }

  void _snack(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.lost : AppColors.found,
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 55,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _imageBytes = bytes);
    } catch (e) {
      if (mounted) _snack('Gagal mengambil foto: $e');
    }
  }

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (t == null) return;
    setState(() {
      _date = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageBytes == null) {
      _snack('Foto barang wajib diunggah');
      return;
    }
    if (_date.isAfter(DateTime.now())) {
      _snack('Waktu kejadian tidak boleh di masa depan');
      return;
    }
    final encoded = base64Encode(_imageBytes!);
    if (encoded.length > 800000) {
      _snack('Ukuran foto terlalu besar, pilih foto lain');
      return;
    }

    final auth = context.read<AuthProvider>();
    final secret = _secret.text.trim();

    final report = ReportModel(
      id: '',
      type: widget.type,
      name: _name.text.trim(),
      category: _category!,
      color: _color!,
      description: _desc.text.trim(),
      location: _location.text.trim(),
      date: _date,
      imageBase64: encoded,
      secretDetail: secret.isEmpty ? null : secret,
      userId: auth.uid,
      userName: auth.displayName,
      status: AppData.statusOpen,
      createdAt: DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await context.read<ReportProvider>().add(report);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil disimpan'),
          backgroundColor: AppColors.found,
        ),
      );
    } catch (e) {
      if (mounted) _snack('Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _isLost ? AppColors.lost : AppColors.found;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLost ? 'Lapor Barang Hilang' : 'Lapor Barang Temuan'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _pickImage(ImageSource.gallery),
                  child: Container(
                    height: 190,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _imageBytes == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined,
                                  size: 40, color: color),
                              const SizedBox(height: 6),
                              const Text('Ketuk untuk pilih foto barang'),
                            ],
                          )
                        : Image.memory(_imageBytes!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Kamera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Galeri'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  decoration:
                      const InputDecoration(labelText: 'Nama / Jenis Barang'),
                  validator: (v) => Validators.minLength(v, 'Nama barang', 3),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration:
                      const InputDecoration(labelText: 'Kategori Barang'),
                  items: AppData.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v),
                  validator: (v) => v == null ? 'Kategori wajib dipilih' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _color,
                  decoration: const InputDecoration(labelText: 'Warna Barang'),
                  items: AppData.colors
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _color = v),
                  validator: (v) => v == null ? 'Warna wajib dipilih' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Ciri-ciri Khusus',
                    hintText: 'Contoh: ada gantungan kunci, retak di pojok',
                  ),
                  validator: (v) => Validators.minLength(v, 'Ciri-ciri', 5),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _location,
                  decoration: InputDecoration(
                    labelText:
                        _isLost ? 'Lokasi Kehilangan' : 'Lokasi Penemuan',
                    prefixIcon: const Icon(Icons.place_outlined),
                  ),
                  validator: (v) => Validators.required(v, 'Lokasi'),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDateTime,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: _isLost
                          ? 'Perkiraan Waktu Kehilangan'
                          : 'Waktu Penemuan',
                      prefixIcon: const Icon(Icons.event),
                    ),
                    child: Text(DateFormat('dd MMM yyyy, HH:mm').format(_date)),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _secret,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Detail Rahasia untuk Verifikasi (opsional)',
                    hintText: 'Contoh: isi dompet, wallpaper HP. Tidak ditampilkan ke orang lain',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: color),
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('KIRIM LAPORAN'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}