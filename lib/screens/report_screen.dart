import 'dart:convert';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_colors.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/page_header.dart';
import '../widgets/primary_button.dart';
import '../widgets/segmented_tabs.dart';

class ReportScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const ReportScreen({super.key, this.onBack});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int _type = 0; // 0 = Barang Hilang, 1 = Barang Temuan
  String? _category;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isSubmitting = false;

  final _nameC = TextEditingController();
  final _locationC = TextEditingController();
  final _dateC = TextEditingController();
  final _descC = TextEditingController();
  final _picker = ImagePicker();
  final _dbService = DatabaseService();

  static const _categories = ['Elektronik', 'Dokumen', 'Tas', 'Kunci', 'Lainnya'];
  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  @override
  void dispose() {
    _nameC.dispose();
    _locationC.dispose();
    _dateC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
    );
    if (picked != null) {
      _dateC.text = '${picked.day} ${_months[picked.month - 1]} ${picked.year}';
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 70,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = file.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _selectedImageName = null;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final empty = _category == null ||
        _nameC.text.trim().isEmpty ||
        _locationC.text.trim().isEmpty ||
        _dateC.text.trim().isEmpty ||
        _descC.text.trim().isEmpty;

    if (empty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Lengkapi semua data terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final List<String> images = [];
      if (_selectedImageBytes != null) {
        final b64 = base64Encode(_selectedImageBytes!);
        images.add('data:image/jpeg;base64,$b64');
      }

      final newItem = LostItem(
        userId: user?.uid ?? 'guest_user',
        name: _nameC.text.trim(),
        category: _category!,
        date: _dateC.text.trim(),
        location: _locationC.text.trim(),
        description: _descC.text.trim(),
        found: _type == 1,
        contactName: user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : (user?.email?.split('@').first ?? 'Mahasiswa Unsika'),
        contactPhone: '+62 81234567890',
        images: images,
      );

      await _dbService.addItem(newItem);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF2E8B57),
          content: Text('Laporan berhasil dikirim ke database!'),
        ),
      );

      setState(() {
        _category = null;
        _selectedImageBytes = null;
        _selectedImageName = null;
      });
      _nameC.clear();
      _locationC.clear();
      _dateC.clear();
      _descC.clear();

      widget.onBack?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
          content: Text('Gagal mengirim laporan: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _type == 0 ? 'Tanggal Kehilangan' : 'Tanggal Ditemukan';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            PageHeader(title: 'Lapor Barang', onBack: widget.onBack),
            const SizedBox(height: 16),
            SegmentedTabs(
              labels: const ['Barang Hilang', 'Barang Temuan'],
              selected: _type,
              onChanged: (i) => setState(() => _type = i),
            ),
            const SizedBox(height: 16),
            _label('Kategori Barang'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              decoration: _decoration('Pilih Kategori'),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 14),
            _label('Nama Barang'),
            TextField(
              controller: _nameC,
              decoration: _decoration('Masukkan Nama Barang'),
            ),
            const SizedBox(height: 14),
            _label('Lokasi'),
            TextField(
              controller: _locationC,
              decoration: _decoration(
                'Pilih Lokasi',
                prefix: Icons.location_on,
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Align(
                key: ValueKey(dateLabel),
                alignment: Alignment.centerLeft,
                child: _label(dateLabel),
              ),
            ),
            TextField(
              controller: _dateC,
              readOnly: true,
              onTap: _pickDate,
              decoration: _decoration(
                'Pilih Tanggal',
                prefix: Icons.calendar_month_outlined,
              ),
            ),
            const SizedBox(height: 14),
            _label('Deskripsi'),
            TextField(
              controller: _descC,
              minLines: 1,
              maxLines: 4,
              decoration: _decoration('Jelaskan Detail Barang'),
            ),
            const SizedBox(height: 14),
            const Text(
              'Upload Foto',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            _uploadBox(),
            const SizedBox(height: 20),
            PrimaryButton(
              text: _isSubmitting ? 'Mengirim...' : 'Kirim Laporan',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: AppColors.maroon,
          ),
        ),
      );

  InputDecoration _decoration(String hint, {IconData? prefix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border, width: 1.5),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: prefix != null
          ? Icon(prefix, color: AppColors.maroon, size: 22)
          : null,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.maroon, width: 1.5),
      ),
    );
  }

  Widget _uploadBox() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _selectedImageBytes != null
          ? Container(
              key: const ValueKey('preview'),
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.maroon, width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.5),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      _selectedImageBytes!,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black87, Colors.transparent],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selectedImageName ?? 'Foto terpilih',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Ganti',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: _removeImage,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : GestureDetector(
              key: const ValueKey('empty'),
              onTap: _pickImage,
              child: CustomPaint(
                foregroundPainter:
                    _DashedBorderPainter(const Color(0xFFB06A80)),
                child: Container(
                  height: 118,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBDCDC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_camera_outlined,
                          size: 34, color: AppColors.maroonDark),
                      SizedBox(height: 8),
                      Text('Klik untuk memilih foto barang',
                          style:
                              TextStyle(fontSize: 12, color: Colors.black87)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  _DashedBorderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(10)));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}