import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/tugas_piket_repository.dart';
import '../../domain/models/tugas_piket.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/fade_slide_in.dart';
import '../core/widgets/shimmer.dart';
import 'checklist_view_model.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen>
    with AutomaticKeepAliveClientMixin {
  late final ChecklistViewModel _vm;
  late final TugasPiketRepository _repo;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _repo = context.read<TugasPiketRepository>();
    _vm = ChecklistViewModel(_repo)..load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
        listenable: Listenable.merge([_vm, _repo]),
        builder: (context, _) {
          if (!_vm.hasLoaded) {
            if (_vm.error != null && !_vm.isLoading) {
              return ErrorView(message: _vm.error!, onRetry: _vm.load);
            }
            return const ShimmerList(count: 6, height: 72);
          }
          final belum = _vm.belumSelesai;
          final selesai = _vm.selesai;
          final progress = _vm.total == 0 ? 0.0 : selesai.length / _vm.total;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              AppCard(
                gradient: AppColors.softGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${selesai.length} dari ${_vm.total} tugas selesai',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          backgroundColor: Colors.white,
                          valueColor: const AlwaysStoppedAnimation(
                              AppColors.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _Header('Belum Selesai', belum.length),
              const SizedBox(height: 8),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  children: belum.isEmpty
                      ? const [_EmptyNote('Semua tugas sudah selesai!')]
                      : [for (final t in belum) _item(t)],
                ),
              ),
              const SizedBox(height: 20),
              _Header('Selesai', selesai.length),
              const SizedBox(height: 8),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  children: selesai.isEmpty
                      ? const [_EmptyNote('Belum ada tugas yang selesai.')]
                      : [for (final t in selesai) _item(t)],
                ),
              ),
            ],
          );
        },
    );
  }

  Widget _item(TugasPiket t) {
    return FadeSlideIn(
      key: ValueKey('${t.id}-${t.selesai}'),
      offset: 14,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          padding: EdgeInsets.zero,
          child: CheckboxListTile(
            value: t.selesai,
            onChanged: (v) => _vm.toggle(t.id, v ?? false),
            activeColor: AppColors.primary,
            controlAffinity: ListTileControlAffinity.leading,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
            title: Text(
              t.judul,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: t.selesai ? AppColors.muted : AppColors.ink,
                decoration:
                    t.selesai ? TextDecoration.lineThrough : TextDecoration.none,
              ),
            ),
            subtitle: Text('${t.penanggungJawab} • ${t.hari}'),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title, this.count);

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$count',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.magenta)),
        ),
      ],
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text, style: const TextStyle(color: AppColors.muted)),
    );
  }
}
