import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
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
  final _phoneC = TextEditingController();
  final _descC = TextEditingController();
  final _picker = ImagePicker();
  final _dbService = DatabaseService();

  static const _categories = [
    'Elektronik',
    'Dokumen',
    'Tas',
    'Kunci',
    'Lainnya',
  ];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _prefillUserPhone();
  }

  Future<void> _prefillUserPhone() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      final data = await _dbService.getUser(user.uid);
      final phone = (data?['phone'] as String?)?.trim();
      if (mounted && phone != null && phone.isNotEmpty && _phoneC.text.isEmpty) {
        _phoneC.text = phone;
      }
    } catch (_) {
      // Abaikan jika profil belum tersimpan di Firestore
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _locationC.dispose();
    _dateC.dispose();
    _phoneC.dispose();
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

  Future<void> _showImageSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih Sumber Foto',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.maroonSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_outlined,
                      color: AppColors.maroon),
                ),
                title: const Text('Galeri',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Pilih foto dari penyimpanan perangkat',
                    style: TextStyle(fontSize: 12, color: AppColors.grey)),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.maroonSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_camera_outlined,
                      color: AppColors.maroon),
                ),
                title: const Text('Kamera',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Ambil foto barang secara langsung',
                    style: TextStyle(fontSize: 12, color: AppColors.grey)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source != null) {
      await _pickImage(source);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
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
        _phoneC.text.trim().isEmpty ||
        _descC.text.trim().isEmpty;

    if (empty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua data wajib terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = AuthService.currentUser;
      final List<String> images = [];
      if (_selectedImageBytes != null) {
        final b64 = base64Encode(_selectedImageBytes!);
        images.add('data:image/jpeg;base64,$b64');
      }

      String contactName = user?.displayName?.trim().isNotEmpty == true
          ? user!.displayName!.trim()
          : (user?.email?.split('@').first ?? 'Mahasiswa Unsika');

      if (user != null) {
        try {
          final userDoc = await _dbService.getUser(user.uid);
          final savedName = (userDoc?['name'] as String?)?.trim();
          if (savedName != null && savedName.isNotEmpty) {
            contactName = savedName;
          }
          // Simpan nomor telepon terbaru ke profil user
          await _dbService.saveUser(
            uid: user.uid,
            name: contactName,
            email: user.email ?? '',
            phone: _phoneC.text.trim(),
          );
        } catch (_) {}
      }

      final newItem = LostItem(
        userId: user?.uid ?? '',
        name: _nameC.text.trim(),
        category: _category!,
        date: _dateC.text.trim(),
        location: _locationC.text.trim(),
        description: _descC.text.trim(),
        found: _type == 1,
        contactName: contactName,
        contactPhone: _phoneC.text.trim(),
        images: images,
      );

      await _dbService.addItem(newItem);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.foundFg,
          content: Text('Laporan berhasil dikirim!'),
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
          backgroundColor: AppColors.lostFg,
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
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              title: 'Lapor Barang',
              subtitle: 'Isi informasi barang secara jelas agar mudah ditemukan',
              onBack: widget.onBack,
            ),
            const SizedBox(height: 18),
            SegmentedTabs(
              labels: const ['Barang Hilang', 'Barang Temuan'],
              selected: _type,
              onChanged: (i) => setState(() => _type = i),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Kategori Barang'),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_category),
                    initialValue: _category,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.grey,
                    ),
                    decoration: _decoration(
                      'Pilih kategori barang',
                      prefix: Icons.category_outlined,
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: 14),
                  _label('Nama Barang'),
                  TextField(
                    controller: _nameC,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 14),
                    decoration: _decoration(
                      'Contoh: Dompet kulit cokelat / Kunci motor',
                      prefix: Icons.inventory_2_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _label('Lokasi'),
                  TextField(
                    controller: _locationC,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 14),
                    decoration: _decoration(
                      'Contoh: Depan Gedung Fasilkom / Perpustakaan',
                      prefix: Icons.location_on_outlined,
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
                    style: const TextStyle(fontSize: 14),
                    decoration: _decoration(
                      'Pilih tanggal',
                      prefix: Icons.calendar_month_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _label('Nomor WhatsApp / Telepon'),
                  TextField(
                    controller: _phoneC,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 14),
                    decoration: _decoration(
                      'Contoh: 081234567890',
                      prefix: Icons.phone_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _label('Deskripsi'),
                  TextField(
                    controller: _descC,
                    minLines: 3,
                    maxLines: 5,
                    style: const TextStyle(fontSize: 14),
                    decoration: _decoration(
                      'Jelaskan ciri khas barang, warna, atau detail lokasi...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Text(
                        'Foto Barang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '(Opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _uploadBox(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Kirim Laporan',
              icon: Icons.send_rounded,
              isLoading: _isSubmitting,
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
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      );

  InputDecoration _decoration(String hint, {IconData? prefix}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border, width: 1.2),
    );
    return InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIcon: prefix != null
          ? Icon(prefix, color: AppColors.maroon, size: 20)
          : null,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.maroon, width: 1.6),
      ),
    );
  }

  Widget _uploadBox() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: _selectedImageBytes != null
          ? Container(
              key: const ValueKey('preview'),
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.maroon, width: 1.4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.5),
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
                          horizontal: 12,
                          vertical: 10,
                        ),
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _showImageSourceSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Ganti',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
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
              onTap: _showImageSourceSheet,
              child: CustomPaint(
                foregroundPainter: _DashedBorderPainter(
                  AppColors.maroon.withValues(alpha: 0.45),
                ),
                child: Container(
                  height: 126,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.maroonSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo_outlined,
                          size: 22,
                          color: AppColors.maroon,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Unggah Foto Barang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.maroonDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Pilih dari galeri atau ambil foto langsung',
                        style: TextStyle(fontSize: 11.5, color: AppColors.grey),
                      ),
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
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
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
