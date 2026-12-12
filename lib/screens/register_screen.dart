import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../core/database_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/brand_header.dart';
import '../widgets/primary_button.dart';
import 'main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameC = TextEditingController();
  final _npmC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _passC = TextEditingController();
  final _dbService = DatabaseService();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameC.dispose();
    _npmC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _passC.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameC.text.trim().isEmpty || _npmC.text.trim().isEmpty) {
      setState(() => _error = 'Nama lengkap dan NPM wajib diisi');
      return;
    }
    if (_passC.text.length < 6) {
      setState(() => _error = 'Password minimal 6 karakter');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final err = await AuthService.registerWithEmail(
      _emailC.text,
      _passC.text,
      displayName: _nameC.text.trim(),
    );

    if (err == null) {
      final user = AuthService.currentUser;
      if (user != null) {
        try {
          await _dbService.saveUser(
            uid: user.uid,
            name: _nameC.text.trim(),
            email: _emailC.text.trim(),
            npm: _npmC.text.trim(),
            phone: _phoneC.text.trim(),
          );
        } catch (_) {
          // Lanjutkan masuk meski penyimpanan profil tertunda
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });

    if (err == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _registerGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await AuthService.loginWithGoogle();
    if (err == null) {
      final user = AuthService.currentUser;
      if (user != null) {
        try {
          await _dbService.saveUser(
            uid: user.uid,
            name: user.displayName ?? user.email?.split('@').first ?? 'Mahasiswa',
            email: user.email ?? '',
          );
        } catch (_) {}
      }
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
    if (err == null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              const BrandHeader(),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daftar Akun',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.maroon,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Buat akun untuk melaporkan barang hilang atau temuan di kampus',
                      style: TextStyle(fontSize: 13, color: AppColors.grey),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.maroonSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.maroon,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Gunakan akun Google @student.unsika.ac.id untuk daftar cepat, atau lengkapi form di bawah.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.maroonDark,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _loading ? null : _registerGoogle,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'G',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4285F4),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Daftar dengan Google',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'atau isi form',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.grey),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama lengkap',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      controller: _nameC,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'NPM',
                      hint: 'Masukkan NPM',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.badge_outlined,
                      textInputAction: TextInputAction.next,
                      controller: _npmC,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Email Mahasiswa',
                      hint: 'nama@student.unsika.ac.id',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      textInputAction: TextInputAction.next,
                      controller: _emailC,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Nomor WhatsApp / Telepon',
                      hint: '08xxxxxxxxxx',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      textInputAction: TextInputAction.next,
                      controller: _phoneC,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Password',
                      hint: 'Minimal 6 karakter',
                      isPassword: true,
                      prefixIcon: Icons.lock_outline_rounded,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _register(),
                      controller: _passC,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lostBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.lostFg.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.lostFg,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.lostFg,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: 'Daftar',
                      isLoading: _loading,
                      onPressed: _register,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Sudah punya akun? ',
                      style: TextStyle(fontSize: 13.5, color: AppColors.grey),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.maroon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
