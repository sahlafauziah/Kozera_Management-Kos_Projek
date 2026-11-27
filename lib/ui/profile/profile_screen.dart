import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../domain/models/app_user.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/avatar_initial.dart';
import '../core/widgets/fade_slide_in.dart';
import '../core/widgets/section_title.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _versi = '1.0.0';
  static const _namaPemilik = 'Ibu Sari (Pemilik Kos)';

  // Dua metode pembayaran kos. Ganti dengan data asli pemilik kos.
  static const _metodeBayar = <_MetodeBayar>[
    _MetodeBayar(
      jenis: 'E-Wallet',
      nama: 'DANA',
      nomor: '0812-3456-7890',
      pemilik: _namaPemilik,
      icon: Icons.account_balance_wallet_rounded,
    ),
    _MetodeBayar(
      jenis: 'Rekening Bank',
      nama: 'Bank BCA',
      nomor: '1234-5678-90',
      pemilik: _namaPemilik,
      icon: Icons.account_balance_rounded,
    ),
  ];

  void _snack(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(pesan)),
    );
  }

  Future<void> _salin(BuildContext context, _MetodeBayar m) async {
    await Clipboard.setData(ClipboardData(text: m.nomor.replaceAll('-', '')));
    if (context.mounted) {
      _snack(context, 'Nomor ${m.jenis.toLowerCase()} ${m.nama} disalin');
    }
  }

  Future<void> _keluar(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Kozera?'),
        content: const Text('Kamu yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin == true && context.mounted) {
      _snack(context, 'Autentikasi belum tersedia, kamu tetap di aplikasi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();
    final user = session.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          FadeSlideIn(
            child: AppCard(
              gradient: AppColors.heroGradient,
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  AvatarInitial(name: user.nama, size: 84),
                  const SizedBox(height: 12),
                  Text(
                    user.nama,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(user.email,
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(user.roleLabel,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    onPressed: () => _snack(context,
                        'Ganti foto dari galeri membutuhkan package image_picker (belum dipasang).'),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Ganti foto profil'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mode pengujian role',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<UserRole>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: AppColors.pinkSoft,
                        selectedForegroundColor: AppColors.primary,
                      ),
                      segments: const [
                        ButtonSegment(
                            value: UserRole.admin, label: Text('Admin')),
                        ButtonSegment(
                            value: UserRole.penghuni, label: Text('Penghuni')),
                      ],
                      selected: {user.role},
                      onSelectionChanged: (s) =>
                          context.read<UserSession>().setRole(s.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const FadeSlideIn(
            delay: Duration(milliseconds: 140),
            child: SectionTitle('Pembayaran Kos'),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _metodeBayar.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            FadeSlideIn(
              delay: Duration(milliseconds: 140 + 40 * i),
              child: _MetodeBayarCard(
                metode: _metodeBayar[i],
                onSalin: () => _salin(context, _metodeBayar[i]),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  SwitchListTile(
                    value: session.notifAktif,
                    onChanged: context.read<UserSession>().setNotifAktif,
                    activeColor: AppColors.primary,
                    secondary: const Icon(Icons.notifications_rounded,
                        color: AppColors.magenta),
                    title: const Text('Notifikasi'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.manage_accounts_rounded,
                        color: AppColors.magenta),
                    title: const Text('Pengaturan akun'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        _snack(context, 'Pengaturan akun belum tersedia.'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded,
                        color: AppColors.magenta),
                    title: const Text('Tentang aplikasi'),
                    subtitle: const Text('KOZERA versi $_versi'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'KOZERA',
                      applicationVersion: _versi,
                      applicationLegalese:
                          'Kos Management Application - Kelola Kos Jadi Lebih Mudah',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: const Duration(milliseconds: 260),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade400,
                side: BorderSide(color: Colors.red.shade200),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _keluar(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetodeBayar {
  const _MetodeBayar({
    required this.jenis,
    required this.nama,
    required this.nomor,
    required this.pemilik,
    required this.icon,
  });

  final String jenis;
  final String nama;
  final String nomor;
  final String pemilik;
  final IconData icon;
}

class _MetodeBayarCard extends StatelessWidget {
  const _MetodeBayarCard({required this.metode, required this.onSalin});

  final _MetodeBayar metode;
  final VoidCallback onSalin;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.softGradient,
      child: Row(
        children: [
          Icon(metode.icon, color: AppColors.magenta, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(metode.jenis,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.magenta)),
                Text(metode.nama,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(metode.nomor,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                Text('a.n. ${metode.pemilik}',
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.muted)),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onSalin,
            tooltip: 'Salin nomor ${metode.jenis.toLowerCase()}',
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
    );
  }
}
