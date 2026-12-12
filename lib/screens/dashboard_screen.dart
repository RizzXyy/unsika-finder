import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/unsika_logo.dart';
import '../widgets/item_image.dart';
import 'detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onReport;
  const DashboardScreen({super.key, this.onReport});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _category = 0; // 0 = Semua
  String _query = '';
  final _searchC = TextEditingController();
  final _dbService = DatabaseService();

  final _categories = const [
    (Icons.grid_view_rounded, 'Semua'),
    (Icons.desktop_windows_outlined, 'Elektronik'),
    (Icons.description_outlined, 'Dokumen'),
    (Icons.backpack_outlined, 'Tas'),
    (Icons.vpn_key_outlined, 'Kunci'),
  ];

  static const _fallbackItems = [
    LostItem(
      id: 'item_1',
      name: 'Dompet',
      category: 'Dokumen',
      date: '12 Oktober 2026',
      location: 'Depan Gedung Fasilkom',
      description:
          'Ditemukan dompet berwarna coklat di depan lobi gedung fakultas ilmu komputer. Kondisi masih bagus dan berisi beberapa kartu',
      found: true,
      contactName: 'Rizki Isma Ramadhani',
      contactPhone: '+62 81234567890',
      images: ['assets/images/dompet.jpeg'],
    ),
    LostItem(
      id: 'item_2',
      name: 'Kunci Motor',
      category: 'Kunci',
      date: '09 Oktober 2026',
      location: 'Parkiran Fakultas Teknik',
      description:
          'Kunci motor dengan gantungan kunci hitam hilang di area parkiran Fakultas Teknik.',
      found: false,
      contactName: 'Andi Pratama',
      contactPhone: '+62 81200000001',
      images: ['assets/images/kuncimotor.jpg'],
    ),
    LostItem(
      id: 'item_3',
      name: 'Charger Laptop',
      category: 'Elektronik',
      date: '05 Oktober 2026',
      location: 'Perpustakaan',
      description:
          'Ditemukan charger laptop warna hitam di meja baca lantai 2 perpustakaan.',
      found: true,
      contactName: 'Siti Rahma',
      contactPhone: '+62 81200000002',
      images: ['assets/images/chargerlaptop.png'],
    ),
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
      final q = _query.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _header(),
            const SizedBox(height: 18),
            _searchBar(),
            const SizedBox(height: 16),
            _banner(),
            const SizedBox(height: 18),
            _categoryRow(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Barang Terbaru',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.maroon)),
                GestureDetector(
                  onTap: () {
                    _searchC.clear();
                    setState(() {
                      _category = 0;
                      _query = '';
                    });
                  },
                  child: const Row(
                    children: [
                      Text('Lihat Semua',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<LostItem>>(
              stream: _dbService.getAllItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.maroon),
                    ),
                  );
                }

                final rawItems = (snapshot.data != null &&
                        snapshot.data!.isNotEmpty)
                    ? snapshot.data!
                    : _fallbackItems;
                final list = _filterItems(rawItems);

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: list.isEmpty
                      ? Padding(
                          key: const ValueKey('empty'),
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              _query.isNotEmpty
                                  ? 'Tidak ditemukan hasil untuk "$_query"'
                                  : 'Belum ada barang di kategori ini',
                              style: const TextStyle(color: AppColors.grey),
                            ),
                          ),
                        )
                      : Column(
                          key: ValueKey('$_category-$_query-${list.length}'),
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
    return Row(
      children: [
        const UnsikaLogo(size: 36),
        const SizedBox(width: 10),
        const Text('Unsika Finder',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.maroon)),
        const Spacer(),
        const Icon(Icons.notifications_none_rounded,
            color: AppColors.maroon, size: 28),
        const SizedBox(width: 12),
        CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFFD5DFEA),
          child: Icon(Icons.person, color: Colors.blueGrey.shade600),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF6E8A8A), width: 1.5),
      ),
      child: TextField(
        controller: _searchC,
        onChanged: (val) => setState(() => _query = val),
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Cari nama barang atau lokasi...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.grey),
          prefixIcon: const Icon(Icons.search, color: AppColors.grey, size: 20),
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
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pinkBanner,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Laporkan barang hilang atau temuan dengan mudah di Unsika Finder',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.maroon),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: widget.onReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.maroon,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text('Laporkan Sekarang',
                      style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/images/handphone.png',
            width: 110,
            height: 110,
            fit: BoxFit.contain,
            errorBuilder: (ctx, err, st) => const Icon(Icons.smartphone_rounded,
                size: 80, color: AppColors.maroon),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(_categories.length, (i) {
        final selected = i == _category;
        final (icon, label) = _categories[i];
        return GestureDetector(
          onTap: () => setState(() => _category = i),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 52,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? AppColors.maroon : const Color(0xFFEDEEF2),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? AppColors.maroon.withValues(alpha: 0.35)
                          : Colors.black12,
                      blurRadius: selected ? 8 : 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon,
                    color: selected ? Colors.white : AppColors.maroon),
              ),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: AppColors.maroon)),
            ],
          ),
        );
      }),
    );
  }

  Widget _animatedCard(LostItem item, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 250 + (index * 60).clamp(0, 300)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _itemCard(item),
    );
  }

  Widget _itemCard(LostItem item) {
    final badgeBg =
        item.found ? const Color(0xFFD9F0E4) : const Color(0xFFFFD9D9);
    final badgeFg =
        item.found ? const Color(0xFF2E8B57) : const Color(0xFFE53935);
    final heroTag = 'item-img-${item.id.isNotEmpty ? item.id : item.name}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 320),
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: DetailScreen(item: item, heroTag: heroTag),
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black87, width: 1),
          ),
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: ItemImage(
                    path: item.images.isNotEmpty ? item.images.first : null,
                    width: 66,
                    height: 66,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(item.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                        Text(item.date,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.grey)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(item.statusLabel,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: badgeFg)),
                    ),
                    const SizedBox(height: 6),
                    Text(item.location,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.grey)),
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