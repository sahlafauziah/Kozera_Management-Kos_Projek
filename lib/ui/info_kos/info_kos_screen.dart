import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/info_kos_repository.dart';
import '../../domain/models/info_kos.dart';
import '../core/page_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/fade_slide_in.dart';
import '../core/widgets/shimmer.dart';
import 'category_chip.dart';
import 'info_kos_detail_screen.dart';
import 'info_kos_form_screen.dart';
import 'info_kos_view_model.dart';

/// Fitur buatan sendiri: papan informasi & pengumuman kos.
class InfoKosScreen extends StatefulWidget {
  const InfoKosScreen({super.key});

  @override
  State<InfoKosScreen> createState() => _InfoKosScreenState();
}

class _InfoKosScreenState extends State<InfoKosScreen> {
  late final InfoKosViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = InfoKosViewModel(context.read<InfoKosRepository>())..load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    final judul = await Navigator.of(context)
        .push<String>(fadeRoute(InfoKosFormScreen(vm: _vm)));
    if (judul == null || !mounted) return;
    context.read<UserSession>().tambahNotifikasi('Info baru: $judul');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Informasi "$judul" dipublikasikan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Info Kos')),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
        tooltip: 'Buat informasi baru',
        child: const Icon(Icons.add_rounded),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (!_vm.hasLoaded) {
            if (_vm.error != null && !_vm.isLoading) {
              return ErrorView(message: _vm.error!, onRetry: _vm.load);
            }
            return const ShimmerList(count: 4, height: 130);
          }
          final items = _vm.daftar;
          return Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final k in ['Semua', ...InfoKos.kategoriList])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(k),
                          selected: _vm.kategori == k,
                          selectedColor: AppColors.pinkSoft,
                          showCheckmark: false,
                          onSelected: (_) => _vm.setKategori(k),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text('Belum ada informasi.',
                            style: TextStyle(color: AppColors.muted)),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => FadeSlideIn(
                          key: ValueKey('${items[i].id}-${_vm.kategori}'),
                          delay: Duration(milliseconds: 50 * i),
                          child: _InfoCard(
                            info: items[i],
                            onTap: () => Navigator.of(context).push(
                              fadeRoute(InfoKosDetailScreen(
                                vm: _vm,
                                id: items[i].id,
                              )),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.info, required this.onTap});

  final InfoKos info;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final perluRespons = info.opsiRespons.isNotEmpty;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryChip(info.kategori),
              const Spacer(),
              if (perluRespons)
                Icon(
                  info.respons == null
                      ? Icons.pending_actions_rounded
                      : Icons.check_circle_rounded,
                  size: 20,
                  color: info.respons == null
                      ? AppColors.muted
                      : AppColors.mintDark,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            info.judul,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            info.isi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, height: 1.35),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 13, color: AppColors.muted),
              const SizedBox(width: 4),
              Text(info.tanggal,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(width: 14),
              const Icon(Icons.person_outline_rounded,
                  size: 14, color: AppColors.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(info.pembuat,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
