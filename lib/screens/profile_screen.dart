import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/unsika_logo.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback? onOpenHistory;
  const ProfileScreen({super.key, this.onOpenHistory});

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Fitur ini segera hadir'),
      ),
    );
  }

  void _showGuideSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Panduan Unsika Finder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(height: 14),
            _guideStep('1. Laporkan Barang',
                'Buka tab Lapor, pilih jenis laporan (Hilang/Temuan), isi detail dan unggah foto barang.'),
            const SizedBox(height: 10),
            _guideStep('2. Cari & Pantau',
                'Gunakan kolom pencarian atau filter kategori di Beranda untuk memeriksa barang terbaru di kampus.'),
            const SizedBox(height: 10),
            _guideStep('3. Hubungi Pemilik/Penemu',
                'Buka detail barang lalu salin nomor atau hubungi lewat WhatsApp untuk serah terima di area kampus.'),
          ],
        ),
      ),
    );
  }

  static Widget _guideStep(String title, String desc) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(desc,
              style: const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      );

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            UnsikaLogo(size: 32),
            SizedBox(width: 10),
            Text('Unsika Finder',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.maroon)),
          ],
        ),
        content: const Text(
          'Platform pelaporan dan pencarian barang hilang maupun temuan di lingkungan Universitas Singaperbangsa Karawang.\n\nVersi 1.0.0',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup',
                style: TextStyle(
                    color: AppColors.maroon, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar',
                style: TextStyle(color: AppColors.maroon)),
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
    final menus = <(IconData, String, VoidCallback)>[
      (Icons.description_outlined, 'Laporan Saya', onOpenHistory ?? () {}),
      (Icons.history, 'Riwayat Laporan', onOpenHistory ?? () {}),
      (Icons.notifications_none_rounded, 'Notifikasi', () => _soon(context)),
      (Icons.settings_outlined, 'Pengaturan Akun', () => _soon(context)),
      (
        Icons.menu_book_outlined,
        'Bantuan & Panduan',
        () => _showGuideSheet(context)
      ),
      (
        Icons.info_outline,
        'Tentang Aplikasi',
        () => _showAboutDialog(context)
      ),
    ];

    final user = AuthService.currentUser;
    final displayName = user?.displayName ??
        (user?.email != null
            ? user!.email!.split('@').first
            : 'Mahasiswa Unsika');
    final emailOrNpm = user?.email ?? 'Tidak ada email';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          children: [
            const Text('Profil',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.maroonDark,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? const Icon(Icons.person, size: 56, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F2A33))),
                      const SizedBox(height: 4),
                      Text(emailOrNpm,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ...menus.map((m) => InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: m.$3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Icon(m.$1, size: 24, color: Colors.black87),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(m.$2,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700)),
                        ),
                        const Icon(Icons.chevron_right,
                            size: 22, color: Colors.black87),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Keluar',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.maroonDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}