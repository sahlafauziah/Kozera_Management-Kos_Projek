import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/info_kos_repository.dart';
import '../../data/repositories/jadwal_piket_repository.dart';
import '../../data/repositories/kas_repository.dart';
import '../../domain/models/hari.dart';
import '../../domain/models/info_kos.dart';
import '../core/format.dart';
import '../core/page_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/avatar_initial.dart';
import '../core/widgets/count_up.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/fade_slide_in.dart';
import '../core/widgets/floating.dart';
import '../core/widgets/info_tile.dart';
import '../core/widgets/section_title.dart';
import '../core/widgets/shimmer.dart';
import '../info_kos/category_chip.dart';
import '../info_kos/info_kos_detail_screen.dart';
import '../info_kos/info_kos_view_model.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _vm;
  late final JadwalPiketRepository _jadwalRepo;
  late final InfoKosRepository _infoRepo;

  @override
  void initState() {
    super.initState();
    _jadwalRepo = context.read<JadwalPiketRepository>();
    _infoRepo = context.read<InfoKosRepository>();
    _vm = HomeViewModel(_jadwalRepo, context.read<KasRepository>(), _infoRepo)
      ..load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Rebuild saat ViewModel, jadwal, atau info berubah.
        child: ListenableBuilder(
          listenable: Listenable.merge([_vm, _jadwalRepo, _infoRepo]),
          builder: (context, _) {
            if (!_vm.hasLoaded) {
              if (_vm.error != null && !_vm.isLoading) {
                return ErrorView(message: _vm.error!, onRetry: _vm.load);
              }
              return const ShimmerList(count: 5, height: 110);
            }
            return _HomeContent(vm: _vm, onNavigate: widget.onNavigate);
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.vm, required this.onNavigate});

  final HomeViewModel vm;
  final ValueChanged<int> onNavigate;

  static Duration _d(int i) => Duration(milliseconds: 70 * i);

  Future<void> _bukaDetail(BuildContext context, InfoKos info) async {
    final infoVm = InfoKosViewModel(context.read<InfoKosRepository>());
    await infoVm.load();
    if (!context.mounted) return;
    await Navigator.of(context)
        .push(fadeRoute(InfoKosDetailScreen(vm: infoVm, id: info.id)));
    infoVm.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = vm.infoTerbaru;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        FadeSlideIn(child: _Header(onProfil: () => onNavigate(3))),
        const SizedBox(height: 20),
        FadeSlideIn(delay: _d(1), child: const _WelcomeCard()),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: _d(2),
          child: SectionTitle(
            'Info Kos',
            actionLabel: 'Lihat semua',
            onAction: () => onNavigate(2),
          ),
        ),
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: _d(2),
          child: info.isEmpty
              ? const AppCard(
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Belum ada informasi kos.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              : _InfoCarousel(
                  items: info,
                  onTap: (i) => _bukaDetail(context, i),
                ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(delay: _d(3), child: const SectionTitle('Informasi Kas')),
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: _d(3),
          child: _KasCard(vm: vm),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: _d(3),
          child: SectionTitle('Jadwal Piket Hari Ini (${Hari.hariIni})'),
        ),
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: _d(3),
          child: AppCard(
            child: vm.jadwalHariIni.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Tidak ada jadwal piket hari ini.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : Column(
                    children: [
                      for (final j in vm.jadwalHariIni)
                        InfoTile(
                          leading: AvatarInitial(name: j.namaPenghuni),
                          title: j.namaPenghuni,
                          subtitle: 'Kamar ${j.nomorKamar}',
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 24),
        FadeSlideIn(delay: _d(4), child: const SectionTitle('Aktivitas Kos')),
        const SizedBox(height: 8),
        FadeSlideIn(
          delay: _d(4),
          child: AppCard(
            child: Column(
              children: [
                for (final t in vm.transaksi.reversed.take(4))
                  InfoTile(
                    leading: _IconBubble(
                      icon: t.pemasukan
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      bg: t.pemasukan ? AppColors.mint : AppColors.peach,
                      fg: t.pemasukan
                          ? AppColors.mintDark
                          : AppColors.peachDark,
                    ),
                    title: t.keterangan,
                    subtitle: t.tanggal,
                    trailing: Text(
                      '${t.pemasukan ? '+' : '-'}${rupiah(t.jumlah)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: t.pemasukan
                            ? AppColors.mintDark
                            : AppColors.peachDark,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Carousel kartu Info Kos: bergeser otomatis tiap 4 detik, bisa digeser
/// manual, dengan indikator titik.
class _InfoCarousel extends StatefulWidget {
  const _InfoCarousel({required this.items, required this.onTap});

  final List<InfoKos> items;
  final ValueChanged<InfoKos> onTap;

  @override
  State<_InfoCarousel> createState() => _InfoCarouselState();
}

class _InfoCarouselState extends State<_InfoCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _mulaiTimer();
  }

  void _mulaiTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients || widget.items.length < 2) return;
      final next = (_page + 1) % widget.items.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _InfoCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.items.length) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _controller,
            itemCount: items.length,
            onPageChanged: (i) {
              setState(() => _page = i);
              _mulaiTimer(); // beri jeda setelah geser manual
            },
            itemBuilder: (context, i) {
              final info = items[i];
              final style = kategoriStyle(info.kategori);
              return Padding(
                padding: const EdgeInsets.only(right: 12, bottom: 8),
                child: AppCard(
                  color: style.bg,
                  onTap: () => widget.onTap(info),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoryChip(info.kategori),
                          const Spacer(),
                          Text(
                            info.tanggal,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: style.fg,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        info.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          info.isi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            height: 1.35,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : AppColors.lavender,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onProfil});

  final VoidCallback onProfil;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<UserSession>();
    return Row(
      children: [
        GestureDetector(
          onTap: onProfil,
          child: AvatarInitial(name: session.user.nama, size: 52),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${session.user.nama.split(' ').first}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const Text(
                'Selamat datang di Kozera',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        _BellButton(
          count: session.notifCount,
          onTap: () => _showNotifikasi(context),
        ),
      ],
    );
  }

  void _showNotifikasi(BuildContext context) {
    final session = context.read<UserSession>();
    final items = session.notifikasi;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Notifikasi'),
            const SizedBox(height: 8),
            for (final n in items)
              InfoTile(
                leading: const _IconBubble(
                  icon: Icons.notifications_rounded,
                  bg: AppColors.lavender,
                  fg: AppColors.magenta,
                ),
                title: n,
              ),
          ],
        ),
      ),
    );
    session.tandaiDibaca();
  }
}

class _BellButton extends StatefulWidget {
  const _BellButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  State<_BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<_BellButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.count > 0) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _BellButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count > oldWidget.count) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.rotate(
        angle:
            math.sin(_controller.value * math.pi * 6) *
            0.3 *
            (1 - _controller.value),
        child: child,
      ),
      child: Material(
        color: Colors.white,
        elevation: 3,
        shadowColor: AppColors.primary.withValues(alpha: 0.3),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Badge(
              isLabelVisible: widget.count > 0,
              label: Text('${widget.count}'),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  Widget _dot(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.heroGradient,
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        height: 170,
        child: Stack(
          children: [
            Positioned(
              right: 90,
              top: 4,
              child: Floating(
                amplitude: 5,
                duration: const Duration(seconds: 2),
                child: _dot(12, 0.5),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 6,
              child: Floating(
                amplitude: 6,
                duration: const Duration(milliseconds: 2600),
                child: _dot(18, 0.35),
              ),
            ),
            Positioned(
              right: 60,
              bottom: 0,
              child: Floating(
                amplitude: 4,
                duration: const Duration(milliseconds: 1800),
                child: _dot(8, 0.6),
              ),
            ),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat datang di Kos Muslimah',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Semoga betah dan penuh berkah setiap hari.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Floating(
                      child: Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.home_rounded,
                          size: 54,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, required this.bg, required this.fg});

  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: fg, size: 22),
    );
  }
}

class _KasCard extends StatelessWidget {
  const _KasCard({required this.vm});

  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final ratio = vm.pemasukan == 0
        ? 0.0
        : (vm.pengeluaran / vm.pemasukan).clamp(0.0, 1.0).toDouble();
    return AppCard(
      gradient: AppColors.softGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saldo kas saat ini',
            style: TextStyle(color: AppColors.muted),
          ),
          CountUp(
            value: vm.saldo,
            formatter: rupiah,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _KasMini(
                  icon: Icons.south_west_rounded,
                  label: 'Pemasukan',
                  value: vm.pemasukan,
                  bg: AppColors.mint,
                  fg: AppColors.mintDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KasMini(
                  icon: Icons.north_east_rounded,
                  label: 'Pengeluaran',
                  value: vm.pengeluaran,
                  bg: AppColors.peach,
                  fg: AppColors.peachDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: AppColors.mint,
                valueColor: const AlwaysStoppedAnimation(AppColors.peachDark),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pengeluaran ${(ratio * 100).round()}% dari pemasukan',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _KasMini extends StatelessWidget {
  const _KasMini({
    required this.icon,
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: fg, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CountUp(
                    value: value,
                    formatter: rupiah,
                    style: TextStyle(fontWeight: FontWeight.w800, color: fg),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
