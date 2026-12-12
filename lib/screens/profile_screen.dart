import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../core/database_service.dart';
import '../models/lost_item.dart';
import '../widgets/unsika_logo.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenHistory;
  const ProfileScreen({super.key, this.onOpenHistory});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _dbService = DatabaseService();
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = AuthService.currentUser;
    if (user == null) return;
    try {
      final data = await _dbService.getUser(user.uid);
      if (mounted && data != null) {
        setState(() => _userData = data);
      }
    } catch (_) {}
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur ini segera hadir')),
    );
  }

  void _showGuideSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Panduan Unsika Finder',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                ),
              ),
              const SizedBox(height: 14),
              _guideStep(
                '1',
                'Laporkan Barang',
                'Buka tab Lapor, pilih jenis laporan (Hilang/Temuan), isi detail serta nomor kontak yang bisa dihubungi.',
              ),
              const SizedBox(height: 12),
              _guideStep(
                '2',
                'Cari & Pantau',
                'Gunakan kolom pencarian atau filter kategori di Beranda untuk melihat laporan terbaru di kampus.',
              ),
              const SizedBox(height: 12),
              _guideStep(
                '3',
                'Hubungi & Selesaikan',
                'Buka detail barang untuk menyalin nomor kontak. Jika barang sudah kembali, tandai laporan selesai.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _guideStep(String num, String title, String desc) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.maroonSoft,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                num,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            UnsikaLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'Unsika Finder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
          ],
        ),
        content: const Text(
          'Platform pelaporan dan pencarian barang hilang maupun temuan di lingkungan Universitas Singaperbangsa Karawang.\n\nVersi 1.0.0',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: AppColors.grey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(
                color: AppColors.maroon,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Keluar dari Akun',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Unsika Finder?',
          style: TextStyle(fontSize: 13.5, color: AppColors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.maroon,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await AuthService.logout();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final savedName = (_userData?['name'] as String?)?.trim();
    final savedNpm = (_userData?['npm'] as String?)?.trim();

    final displayName = (savedName != null && savedName.isNotEmpty)
        ? savedName
        : (user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : (user?.email != null
                ? user!.email!.split('@').first
                : 'Mahasiswa Unsika'));
    final email = user?.email ?? 'Belum masuk akun';
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'M';

    final menus = <(IconData, String, String, VoidCallback)>[
      (
        Icons.history_rounded,
        'Riwayat Laporan',
        'Lihat semua laporan yang pernah Anda buat',
        widget.onOpenHistory ?? () {},
      ),
      (
        Icons.notifications_none_rounded,
        'Notifikasi',
        'Atur pemberitahuan status laporan',
        () => _soon(context),
      ),
      (
        Icons.menu_book_outlined,
        'Bantuan & Panduan',
        'Cara melaporkan dan menemukan barang',
        () => _showGuideSheet(context),
      ),
      (
        Icons.info_outline_rounded,
        'Tentang Aplikasi',
        'Informasi versi dan pengembang',
        () => _showAboutDialog(context),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            const Text(
              'Profil',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.maroon, AppColors.maroonDark],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.maroon.withValues(alpha: 0.24),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        if (savedNpm != null && savedNpm.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'NPM $savedNpm',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (user != null) ...[
              const SizedBox(height: 16),
              StreamBuilder<List<LostItem>>(
                stream: _dbService.getUserItemsStream(user.uid),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? const <LostItem>[];
                  final total = items.length;
                  final lost = items.where((e) => !e.found).length;
                  final found = items.where((e) => e.found).length;
                  final resolved = items.where((e) => e.isResolved).length;

                  return Row(
                    children: [
                      _statBox('Total', total, AppColors.maroon),
                      const SizedBox(width: 10),
                      _statBox('Hilang', lost, AppColors.lostFg),
                      const SizedBox(width: 10),
                      _statBox('Temuan', found, AppColors.foundFg),
                      const SizedBox(width: 10),
                      _statBox('Selesai', resolved, AppColors.resolvedFg),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 18),
            Container(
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
                children: List.generate(menus.length, (i) {
                  final (icon, title, subtitle, onTap) = menus[i];
                  return Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.vertical(
                          top: i == 0
                              ? const Radius.circular(16)
                              : Radius.zero,
                          bottom: i == menus.length - 1
                              ? const Radius.circular(16)
                              : Radius.zero,
                        ),
                        onTap: onTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.maroonSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: AppColors.maroon,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 22,
                                color: AppColors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < menus.length - 1)
                        const Divider(height: 1, indent: 66, endIndent: 16),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text(
                  'Keluar',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.lostFg,
                  backgroundColor: AppColors.lostBg,
                  side: BorderSide(
                    color: AppColors.lostFg.withValues(alpha: 0.25),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
