import 'package:flutter/material.dart';
import '../models/lost_item.dart';
import '../widgets/segmented_tabs.dart';
import 'detail_screen.dart';

// ===== Model =====
class RiwayatItem {
  final String nama;
  final String jenis; // 'Hilang' atau 'Temuan'
  final String tanggal;
  final String status; // 'Siap Diambil', 'Selesai', 'Ditemukan'
  final String? gambar; // path asset, boleh null

  const RiwayatItem({
    required this.nama,
    required this.jenis,
    required this.tanggal,
    required this.status,
    this.gambar,
  });

  /// Konversi ke LostItem agar bisa dibuka di DetailScreen
  LostItem toLostItem(int index) => LostItem(
        id: 'riwayat_$index',
        name: nama,
        category: 'Lainnya',
        date: tanggal,
        location: 'Kampus Unsika',
        description:
            'Laporan barang $jenis ($nama) pada $tanggal dengan status saat ini: $status.',
        found: jenis == 'Temuan',
        contactName: 'Mahasiswa Unsika',
        contactPhone: '+62 81234567890',
        images: gambar != null ? [gambar!] : const [],
      );
}

// ===== Data (nama file sesuai folder assets/images) =====
const List<RiwayatItem> daftarRiwayat = [
  RiwayatItem(
    nama: 'Kunci Motor',
    jenis: 'Temuan',
    tanggal: '12 Oktober 2026',
    status: 'Siap Diambil',
    gambar: 'assets/images/kuncimotor.jpg',
  ),
  RiwayatItem(
    nama: 'Charger Laptop',
    jenis: 'Hilang',
    tanggal: '12 Oktober 2026',
    status: 'Selesai',
    gambar: 'assets/images/chargerlaptop.png',
  ),
  RiwayatItem(
    nama: 'Earphone',
    jenis: 'Temuan',
    tanggal: '11 Oktober 2026',
    status: 'Ditemukan',
    gambar: 'assets/images/earphone.jpg',
  ),
  RiwayatItem(
    nama: 'Stand Holder',
    jenis: 'Hilang',
    tanggal: '09 Oktober 2026',
    status: 'Ditemukan',
    gambar: 'assets/images/standholder.jpg',
  ),
  RiwayatItem(
    nama: 'Handphone',
    jenis: 'Temuan',
    tanggal: '08 Oktober 2026',
    status: 'Selesai',
    gambar: 'assets/images/handphone.png',
  ),
  RiwayatItem(
    nama: 'Kipas Tangan',
    jenis: 'Temuan',
    tanggal: '05 Oktober 2026',
    status: 'Siap Diambil',
    gambar: 'assets/images/kipastangan.jpg',
  ),
  RiwayatItem(
    nama: 'Tumbler',
    jenis: 'Hilang',
    tanggal: '02 Oktober 2026',
    status: 'Ditemukan',
    gambar: 'assets/images/tumbler.jpg',
  ),
];

// ===== Screen =====
class HistoryScreen extends StatefulWidget {
  final VoidCallback onBack;
  const HistoryScreen({super.key, required this.onBack});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _tabs = ['Semua', 'Hilang', 'Temuan'];
  int _selectedTab = 0;

  List<RiwayatItem> get _hasil {
    if (_selectedTab == 0) return daftarRiwayat;
    final filter = _tabs[_selectedTab];
    return daftarRiwayat.where((e) => e.jenis == filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _hasil;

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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: ListView.builder(
                key: ValueKey(_selectedTab),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final item = list[i];
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration:
                        Duration(milliseconds: 220 + (i * 55).clamp(0, 280)),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - value)),
                        child: child,
                      ),
                    ),
                    child: RiwayatCard(item: item, index: i),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Card =====
class RiwayatCard extends StatelessWidget {
  final RiwayatItem item;
  final int index;
  const RiwayatCard({super.key, required this.item, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final isHilang = item.jenis == 'Hilang';
    final heroTag = 'riwayat-img-$index-${item.nama}';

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
                item: item.toLostItem(index),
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
                child: _Gambar(path: item.gambar),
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
                            item.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        _StatusChip(status: item.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          item.jenis,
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
                          item.tanggal,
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

// ===== Gambar barang =====
class _Gambar extends StatelessWidget {
  final String? path;
  const _Gambar({this.path});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 64,
      height: 64,
      color: Colors.grey.shade300,
      child: const Icon(Icons.image_outlined, color: Colors.grey),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: path == null
          ? placeholder
          : Image.asset(
              path!,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}

// ===== Chip status =====
class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'Siap Diambil':
        bg = const Color(0xFFDDE3FA);
        fg = const Color(0xFF2B3A8C);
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
        style: TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.w500),
      ),
    );
  }
}