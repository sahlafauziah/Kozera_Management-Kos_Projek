import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/app_user.dart';
import '../../domain/models/info_kos.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/fade_slide_in.dart';
import 'category_chip.dart';
import 'info_kos_view_model.dart';

class InfoKosDetailScreen extends StatelessWidget {
  const InfoKosDetailScreen({super.key, required this.vm, required this.id});

  final InfoKosViewModel vm;
  final int id;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final info = vm.byId(id);
        if (info == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Informasi tidak ditemukan.')),
          );
        }
        final isAdmin =
            context.watch<UserSession>().user.role == UserRole.admin;
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Informasi')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CategoryChip(info.kategori),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      info.judul,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${info.tanggal} • oleh ${info.pembuat}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 80),
                child: AppCard(
                  child: Text(
                    info.isi,
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.5,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              if (info.opsiRespons.isNotEmpty) ...[
                const SizedBox(height: 20),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 160),
                  child: _ResponsCard(vm: vm, info: info),
                ),
              ],
              if (isAdmin && info.opsiRespons.isNotEmpty) ...[
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  child: AppCard(
                    gradient: AppColors.softGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Respons penghuni (tampilan admin)',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: const LinearProgressIndicator(
                            value: 5 / 8,
                            minHeight: 8,
                            backgroundColor: Colors.white,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('5 dari 8 penghuni sudah merespons (dummy)',
                            style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ResponsCard extends StatelessWidget {
  const _ResponsCard({required this.vm, required this.info});

  final InfoKosViewModel vm;
  final InfoKos info;

  @override
  Widget build(BuildContext context) {
    final opsi = info.opsiRespons;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            InfoKos.tipeResponsLabel[info.tipeRespons] ?? 'Respons',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < opsi.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _opsiButton(context, opsi[i])),
              ],
            ],
          ),
          if (info.respons != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.mintDark, size: 18),
                const SizedBox(width: 6),
                Text('Respons kamu: ${info.respons}',
                    style: const TextStyle(color: AppColors.mintDark)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _opsiButton(BuildContext context, String opsi) {
    final selected = info.respons == opsi;
    void onPressed() {
      vm.beriRespons(info.id, opsi);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Respons "$opsi" tersimpan'),
        ),
      );
    }

    return selected
        ? FilledButton(onPressed: onPressed, child: Text(opsi))
        : OutlinedButton(onPressed: onPressed, child: Text(opsi));
  }
}
