import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/unsika_logo.dart';
import 'detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onReport;
  final VoidCallback? onOpenProfile;

  const DashboardScreen({
    super.key,
    this.onReport,
    this.onOpenProfile,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _category = 0; // 0 = Semua
  int _statusFilter = 0; // 0 = Semua, 1 = Hilang, 2 = Ditemukan
  String _query = '';
  final _searchC = TextEditingController();
  final _dbService = DatabaseService();

  static const _categories = [
    (Icons.grid_view_rounded, 'Semua'),
    (Icons.devices_outlined, 'Elektronik'),
    (Icons.description_outlined, 'Dokumen'),
    (Icons.backpack_outlined, 'Tas'),
    (Icons.vpn_key_outlined, 'Kunci'),
    (Icons.category_outlined, 'Lainnya'),
  ];

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<LostItem> _filterItems(List<LostItem> source) {
    return source.where((e) {
      final matchCategory =
          _category == 0 || e.category == _categories[_category].$2;
      final matchStatus = _statusFilter == 0 ||
          (_statusFilter == 1 && !e.found) ||
          (_statusFilter == 2 && e.found);
      final q = _query.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
      return matchCategory && matchStatus && matchQuery;
    }).toList();
  }

  void _resetFilters() {
    _searchC.clear();
    setState(() {
      _category = 0;
      _statusFilter = 0;
      _query = '';
    });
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
    final hasActiveFilter =
        _category != 0 || _statusFilter != 0 || _query.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            _header(),
            const SizedBox(height: 16),
            _searchBar(),
            const SizedBox(height: 16),
            _banner(),
            const SizedBox(height: 20),
            const Text(
              'Kategori',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _categoryRow(),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text(
                  'Barang Terbaru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (hasActiveFilter)
                  GestureDetector(
                    onTap: _resetFilters,
                    child: const Text(
                      'Reset Filter',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.maroon,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _statusFilterChips(),
            const SizedBox(height: 14),
            StreamBuilder<List<LostItem>>(
              stream: _dbService.getAllItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.maroon),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Gagal Memuat Data',
                    message:
                        'Periksa koneksi internet Anda lalu buka kembali halaman ini.',
                  );
                }

                final rawItems = snapshot.data ?? const <LostItem>[];
                final list = _filterItems(rawItems);

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: list.isEmpty
                      ? Padding(
                          key: ValueKey('empty-$hasActiveFilter'),
                          padding: const EdgeInsets.only(top: 6),
                          child: rawItems.isEmpty
                              ? EmptyState(
                                  icon: Icons.inventory_2_outlined,
                                  title: 'Belum Ada Laporan',
                                  message:
                                      'Belum ada barang hilang atau temuan yang dilaporkan. Jadilah yang pertama melaporkan!',
                                  actionLabel: 'Buat Laporan',
                                  onAction: widget.onReport,
                                )
                              : EmptyState(
                                  icon: Icons.search_off_rounded,
                                  title: 'Tidak Ditemukan',
                                  message: _query.trim().isNotEmpty
                                      ? 'Tidak ada laporan yang cocok dengan "${_query.trim()}".'
                                      : 'Belum ada laporan pada filter yang dipilih.',
                                  actionLabel: 'Tampilkan Semua',
                                  onAction: _resetFilters,
                                ),
                        )
                      : Column(
                          key: ValueKey(
                              '$_category-$_statusFilter-$_query-${list.length}'),
                          children: List.generate(
                            list.length,
                            (index) => _animatedCard(list[index], index),
                          ),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final user = AuthService.currentUser;
    final photoUrl = user?.photoURL;
    final initial = (user?.displayName?.isNotEmpty == true
            ? user!.displayName![0]
            : (user?.email?.isNotEmpty == true ? user!.email![0] : 'U'))
        .toUpperCase();

    return Row(
      children: [
        const UnsikaLogo(size: 38),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Unsika Finder',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Lost & Found Kampus Unsika',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: widget.onOpenProfile,
          child: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.maroonSoft,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.maroon,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchC,
        onChanged: (val) => setState(() => _query = val),
        style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Cari nama barang, kategori, atau lokasi...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.grey),
          prefixIcon:
              const Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.grey),
                  onPressed: () {
                    _searchC.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.maroon,
            AppColors.maroonDark,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.maroon.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Lapor Cepat',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kehilangan atau menemukan barang di kampus?',
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: widget.onReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.maroon,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Laporkan Sekarang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Image.asset(
            'assets/images/handphone.png',
            width: 96,
            height: 96,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.smartphone_rounded,
              size: 72,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow() {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final selected = i == _category;
          final (icon, label) = _categories[i];
          return GestureDetector(
            onTap: () => setState(() => _category = i),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: 54,
                  height: 50,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.maroon : AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? AppColors.maroon : AppColors.border,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: selected
                            ? AppColors.maroon.withValues(alpha: 0.28)
                            : Colors.black.withValues(alpha: 0.03),
                        blurRadius: selected ? 10 : 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: selected ? Colors.white : AppColors.maroon,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.maroon : AppColors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statusFilterChips() {
    const labels = ['Semua', 'Hilang', 'Ditemukan'];
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = i == _statusFilter;
        return Padding(
          padding: EdgeInsets.only(right: i < labels.length - 1 ? 8 : 0),
          child: GestureDetector(
            onTap: () => setState(() => _statusFilter = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppColors.maroonSoft : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.maroon : AppColors.border,
                ),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.maroon : AppColors.grey,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _animatedCard(LostItem item, int index) {
    final heroTag = 'dash-item-${item.id.isNotEmpty ? item.id : '$index-${item.name}'}';
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 220 + (index * 50).clamp(0, 260)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: ItemCard(
        item: item,
        heroTag: heroTag,
        onTap: () => _openDetail(item, heroTag),
      ),
    );
  }
}
