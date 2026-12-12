import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/item_image.dart';
import '../widgets/page_header.dart';
import '../widgets/status_badge.dart';

class DetailScreen extends StatefulWidget {
  final LostItem item;
  final String? heroTag;

  const DetailScreen({super.key, required this.item, this.heroTag});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _dbService = DatabaseService();
  int _page = 0;
  late bool _isResolved;
  bool _actionLoading = false;

  LostItem get item => widget.item;

  bool get _isOwner {
    final uid = AuthService.currentUser?.uid;
    return uid != null && uid.isNotEmpty && uid == item.userId && item.id.isNotEmpty;
  }

  int get _pageCount => item.images.isEmpty ? 1 : item.images.length;

  @override
  void initState() {
    super.initState();
    _isResolved = item.isResolved;
  }

  LostItem get _currentItem => LostItem(
        id: item.id,
        userId: item.userId,
        name: item.name,
        category: item.category,
        date: item.date,
        location: item.location,
        description: item.description,
        found: item.found,
        isResolved: _isResolved,
        contactName: item.contactName,
        contactPhone: item.contactPhone,
        images: item.images,
        createdAt: item.createdAt,
      );

  void _copyPhone() {
    if (item.contactPhone.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: item.contactPhone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nomor ${item.contactPhone} berhasil disalin'),
      ),
    );
  }

  Future<void> _markResolved() async {
    if (_actionLoading || _isResolved) return;
    setState(() => _actionLoading = true);
    try {
      await _dbService.markAsResolved(item.id);
      if (!mounted) return;
      setState(() => _isResolved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.foundFg,
          content: Text('Laporan ditandai selesai'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.lostFg,
          content: Text('Gagal memperbarui status: $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Hapus Laporan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Yakin ingin menghapus laporan "${item.name}"? Tindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(fontSize: 13.5, color: AppColors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.lostFg,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yes != true || !mounted) return;
    setState(() => _actionLoading = true);
    try {
      await _dbService.deleteItem(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dihapus')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _actionLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.lostFg,
          content: Text('Gagal menghapus laporan: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tag =
        widget.heroTag ?? 'item-img-${item.id.isNotEmpty ? item.id : item.name}';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Detail Barang',
                onBack: () => Navigator.pop(context),
                trailing: _isOwner
                    ? IconButton(
                        tooltip: 'Hapus Laporan',
                        onPressed: _actionLoading ? null : _confirmDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.lostFg,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Hero(
                tag: tag,
                child: _photoCarousel(),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  StatusBadge(item: _currentItem, large: true),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _infoRow(Icons.sell_outlined, 'Kategori', item.category),
                    const Divider(height: 20),
                    _infoRow(
                      Icons.location_on_outlined,
                      'Lokasi',
                      item.location,
                    ),
                    const Divider(height: 20),
                    _infoRow(
                      Icons.calendar_month_outlined,
                      item.found ? 'Tanggal Ditemukan' : 'Tanggal Kehilangan',
                      item.date,
                    ),
                    const Divider(height: 20),
                    _infoRow(
                      Icons.description_outlined,
                      'Deskripsi',
                      item.description,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _contactCard(),
              if (_isOwner && !_isResolved) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _actionLoading ? null : _markResolved,
                    icon: const Icon(Icons.check_circle_outline_rounded,
                        size: 20),
                    label: const Text(
                      'Tandai Laporan Selesai',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.maroon,
                      side: const BorderSide(
                          color: AppColors.maroon, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoCarousel() {
    final sources = item.images;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          children: [
            PageView.builder(
              itemCount: _pageCount,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) {
                if (sources.isEmpty) {
                  return const ItemImage(
                    path: null,
                    width: double.infinity,
                    height: 220,
                    iconSize: 48,
                  );
                }
                return ItemImage(
                  path: sources[i],
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  iconSize: 48,
                );
              },
            ),
            if (_pageCount > 1)
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_page + 1} / $_pageCount',
                    style: const TextStyle(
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
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.maroonSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: AppColors.maroon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value.isNotEmpty ? value : '-',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contactCard() {
    final hasPhone = item.contactPhone.trim().isNotEmpty;
    final initial = item.contactName.trim().isNotEmpty
        ? item.contactName.trim()[0].toUpperCase()
        : 'M';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.found ? 'Kontak Penemu' : 'Kontak Pelapor',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.foundBg,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foundFg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.contactName.isNotEmpty
                          ? item.contactName
                          : 'Mahasiswa Unsika',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasPhone ? item.contactPhone : 'Nomor belum dicantumkan',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasPhone)
                IconButton(
                  tooltip: 'Salin Nomor',
                  onPressed: _copyPhone,
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.grey,
                  ),
                ),
            ],
          ),
          if (hasPhone) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _copyPhone,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                label: const Text(
                  'Salin Nomor WhatsApp',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.whatsapp,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
