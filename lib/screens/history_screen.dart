import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/item_image.dart';
import '../widgets/segmented_tabs.dart';
import 'detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final VoidCallback onBack;
  const HistoryScreen({super.key, required this.onBack});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _tabs = ['Semua', 'Hilang', 'Temuan'];
  int _selectedTab = 0;
  final _dbService = DatabaseService();

  static const List<LostItem> _fallbackRiwayat = [
    LostItem(
      id: 'riwayat_1',
      name: 'Kunci Motor',
      category: 'Kunci',
      date: '12 Oktober 2026',
      location: 'Parkiran Fakultas Teknik',
      description: 'Laporan barang Temuan (Kunci Motor) pada 12 Oktober 2026.',
      found: true,
      contactName: 'Mahasiswa Unsika',
      contactPhone: '+62 81234567890',
      images: ['assets/images/kuncimotor.jpg'],
    ),
    LostItem(
      id: 'riwayat_2',
      name: 'Charger Laptop',
      category: 'Elektronik',
      date: '12 Oktober 2026',
      location: 'Perpustakaan Unsika',
      description: 'Laporan barang Hilang (Charger Laptop) pada 12 Oktober 2026.',
      found: false,
      isResolved: true,
      contactName: 'Mahasiswa Unsika',
      contactPhone: '+62 81234567890',
      images: ['assets/images/chargerlaptop.png'],
    ),
    LostItem(
      id: 'riwayat_3',
      name: 'Earphone',
      category: 'Elektronik',
      date: '11 Oktober 2026',
      location: 'Gedung Fasilkom',
      description: 'Laporan barang Temuan (Earphone) pada 11 Oktober 2026.',
      found: true,
      contactName: 'Mahasiswa Unsika',
      contactPhone: '+62 81234567890',
      images: ['assets/images/earphone.jpg'],
    ),
  ];

  List<LostItem> _filterItems(List<LostItem> source) {
    if (_selectedTab == 0) return source;
    if (_selectedTab == 1) {
      return source.where((e) => !e.found).toList();
    }
    return source.where((e) => e.found).toList();
  }

  Future<void> _markResolved(LostItem item) async {
    try {
      await _dbService.markAsResolved(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF2E8B57),
          content: Text('Status laporan ditandai Selesai'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }

  Future<void> _deleteItem(LostItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: Text('Yakin ingin menghapus laporan "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _dbService.deleteItem(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Laporan berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus laporan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final stream = (uid != null && uid.isNotEmpty)
        ? _dbService.getUserItemsStream(uid)
        : _dbService.getAllItemsStream();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              widget.onBack();
            }
          },
        ),
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SegmentedTabs(
              labels: _tabs,
              selected: _selectedTab,
              onChanged: (i) => setState(() => _selectedTab = i),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<LostItem>>(
              stream: stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.maroon),
                  );
                }

                final hasRealData =
                    snapshot.data != null && snapshot.data!.isNotEmpty;
                final source =
                    hasRealData ? snapshot.data! : _fallbackRiwayat;
                final list = _filterItems(source);

                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada riwayat laporan di kategori ini',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  );
                }

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: ListView.builder(
                    key: ValueKey('$_selectedTab-${list.length}'),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final item = list[i];
                      final isFirestoreItem =
                          hasRealData && !item.id.startsWith('riwayat_');
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(
                            milliseconds: 220 + (i * 55).clamp(0, 280)),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 12 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: _RiwayatCard(
                          item: item,
                          index: i,
                          canManage: isFirestoreItem,
                          onMarkResolved: () => _markResolved(item),
                          onDelete: () => _deleteItem(item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RiwayatCard extends StatelessWidget {
  final LostItem item;
  final int index;
  final bool canManage;
  final VoidCallback onMarkResolved;
  final VoidCallback onDelete;

  const _RiwayatCard({
    required this.item,
    required this.index,
    required this.canManage,
    required this.onMarkResolved,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isHilang = !item.found;
    final jenis = item.found ? 'Temuan' : 'Hilang';
    final status = item.isResolved
        ? 'Selesai'
        : (item.found ? 'Ditemukan' : 'Hilang');
    final heroTag =
        'riwayat-img-${item.id.isNotEmpty ? item.id : '$index-${item.name}'}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: DetailScreen(
                item: item,
                heroTag: heroTag,
              ),
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black87, width: 1),
          ),
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ItemImage(
                    path: item.images.isNotEmpty ? item.images.first : null,
                    width: 64,
                    height: 64,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        _StatusChip(status: status),
                        if (canManage)
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.more_vert, size: 18),
                            onSelected: (val) {
                              if (val == 'done') onMarkResolved();
                              if (val == 'delete') onDelete();
                            },
                            itemBuilder: (_) => [
                              if (!item.isResolved)
                                const PopupMenuItem(
                                  value: 'done',
                                  child: Text('Tandai Selesai'),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  'Hapus Laporan',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          jenis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: isHilang
                                ? const Color(0xFF7A0C2E)
                                : const Color(0xFF0F5132),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.date,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Hilang':
        bg = const Color(0xFFFFD9D9);
        fg = const Color(0xFFE53935);
        break;
      case 'Ditemukan':
        bg = const Color(0xFFD9F2E3);
        fg = const Color(0xFF0F5132);
        break;
      default: // Selesai
        bg = const Color(0xFFE3E3E3);
        fg = Colors.black87;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}