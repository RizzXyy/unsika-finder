import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/page_header.dart';
import '../widgets/segmented_tabs.dart';
import 'detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback? onReport;

  const HistoryScreen({
    super.key,
    required this.onBack,
    this.onReport,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _tabs = ['Semua', 'Hilang', 'Temuan'];
  int _selectedTab = 0;
  final _dbService = DatabaseService();

  List<LostItem> _filter(List<LostItem> items) {
    if (_selectedTab == 0) return items;
    if (_selectedTab == 1) return items.where((e) => !e.found).toList();
    return items.where((e) => e.found).toList();
  }

  Future<void> _markResolved(LostItem item) async {
    try {
      await _dbService.markAsResolved(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.foundFg,
          content: Text('Status laporan ditandai Selesai'),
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
    }
  }

  Future<void> _deleteItem(LostItem item) async {
    final confirm = await showDialog<bool>(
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

    if (confirm != true || !mounted) return;

    try {
      await _dbService.deleteItem(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.lostFg,
          content: Text('Gagal menghapus laporan: $e'),
        ),
      );
    }
  }

  void _openDetail(LostItem item, String heroTag) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: DetailScreen(item: item, heroTag: heroTag),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            children: [
              PageHeader(
                title: 'Riwayat Laporan',
                subtitle: 'Pantau dan kelola barang yang pernah Anda laporkan',
                onBack: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    widget.onBack();
                  }
                },
              ),
              const SizedBox(height: 16),
              SegmentedTabs(
                labels: _tabs,
                selected: _selectedTab,
                onChanged: (i) => setState(() => _selectedTab = i),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: user == null
                    ? const Center(
                        child: EmptyState(
                          icon: Icons.lock_outline_rounded,
                          title: 'Belum Masuk Akun',
                          message:
                              'Silakan masuk dengan akun Unsika Anda untuk melihat riwayat laporan.',
                        ),
                      )
                    : StreamBuilder<List<LostItem>>(
                        stream: _dbService.getUserItemsStream(user.uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.maroon,
                              ),
                            );
                          }

                          if (snapshot.hasError) {
                            return const Center(
                              child: EmptyState(
                                icon: Icons.cloud_off_rounded,
                                title: 'Gagal Memuat Riwayat',
                                message:
                                    'Terjadi kendala saat mengambil data laporan Anda.',
                              ),
                            );
                          }

                          final allItems = snapshot.data ?? const <LostItem>[];
                          final list = _filter(allItems);

                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: list.isEmpty
                                ? SingleChildScrollView(
                                    key: ValueKey('empty-$_selectedTab'),
                                    padding: const EdgeInsets.only(top: 12),
                                    child: allItems.isEmpty
                                        ? EmptyState(
                                            icon: Icons.history_rounded,
                                            title: 'Belum Ada Riwayat',
                                            message:
                                                'Anda belum pernah mengirim laporan barang hilang maupun temuan.',
                                            actionLabel: 'Buat Laporan',
                                            onAction: widget.onReport,
                                          )
                                        : EmptyState(
                                            icon: Icons.filter_list_off_rounded,
                                            title: 'Tidak Ada Laporan',
                                            message:
                                                'Belum ada laporan pada kategori "${_tabs[_selectedTab]}".',
                                            actionLabel: 'Lihat Semua',
                                            onAction: () => setState(
                                                () => _selectedTab = 0),
                                          ),
                                  )
                                : ListView.builder(
                                    key: ValueKey(
                                        'list-$_selectedTab-${list.length}'),
                                    padding:
                                        const EdgeInsets.only(bottom: 24),
                                    itemCount: list.length,
                                    itemBuilder: (context, i) {
                                      final item = list[i];
                                      final heroTag =
                                          'history-item-${item.id.isNotEmpty ? item.id : '$i-${item.name}'}';
                                      return TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0.0, end: 1.0),
                                        duration: Duration(
                                          milliseconds:
                                              220 + (i * 50).clamp(0, 260),
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, child) =>
                                            Opacity(
                                          opacity: value,
                                          child: Transform.translate(
                                            offset: Offset(0, 12 * (1 - value)),
                                            child: child,
                                          ),
                                        ),
                                        child: ItemCard(
                                          item: item,
                                          heroTag: heroTag,
                                          onTap: () =>
                                              _openDetail(item, heroTag),
                                          trailing: item.id.isNotEmpty
                                              ? SizedBox(
                                                  width: 26,
                                                  height: 24,
                                                  child:
                                                      PopupMenuButton<String>(
                                                    padding: EdgeInsets.zero,
                                                    iconSize: 18,
                                                    icon: const Icon(
                                                      Icons.more_vert_rounded,
                                                      color: AppColors.grey,
                                                    ),
                                                    onSelected: (val) {
                                                      if (val == 'done') {
                                                        _markResolved(item);
                                                      } else if (val ==
                                                          'delete') {
                                                        _deleteItem(item);
                                                      }
                                                    },
                                                    itemBuilder: (_) => [
                                                      if (!item.isResolved)
                                                        const PopupMenuItem(
                                                          value: 'done',
                                                          child: Row(
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .check_circle_outline_rounded,
                                                                size: 18,
                                                                color: AppColors
                                                                    .foundFg,
                                                              ),
                                                              SizedBox(
                                                                  width: 8),
                                                              Text(
                                                                  'Tandai Selesai'),
                                                            ],
                                                          ),
                                                        ),
                                                      const PopupMenuItem(
                                                        value: 'delete',
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .delete_outline_rounded,
                                                              size: 18,
                                                              color: AppColors
                                                                  .lostFg,
                                                            ),
                                                            SizedBox(width: 8),
                                                            Text(
                                                              'Hapus Laporan',
                                                              style: TextStyle(
                                                                color: AppColors
                                                                    .lostFg,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : null,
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
        ),
      ),
    );
  }
}
