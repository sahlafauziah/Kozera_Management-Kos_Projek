import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../data/repositories/jadwal_piket_repository.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/hari.dart';
import '../../domain/models/jadwal_piket.dart';
import '../checklist/checklist_screen.dart';
import '../core/format.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/avatar_initial.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/fade_slide_in.dart';
import '../core/widgets/info_tile.dart';
import '../core/widgets/section_title.dart';
import '../core/widgets/shimmer.dart';
import 'jadwal_form_sheet.dart';
import 'jadwal_view_model.dart';

/// Menu Jadwal: sub-tab Piket (kalender + daftar penghuni) dan Checklist.
class JadwalScreen extends StatelessWidget {
  const JadwalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jadwal'),
              Text(
                'Atur piket dan tugas penghuni',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          toolbarHeight: 64,
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.muted,
            indicatorColor: AppColors.primary,
            tabs: [Tab(text: 'Piket'), Tab(text: 'Checklist')],
          ),
        ),
        body: const TabBarView(
          children: [_PiketTab(), ChecklistScreen()],
        ),
      ),
    );
  }
}

class _PiketTab extends StatefulWidget {
  const _PiketTab();

  @override
  State<_PiketTab> createState() => _PiketTabState();
}

class _PiketTabState extends State<_PiketTab>
    with AutomaticKeepAliveClientMixin {
  late final JadwalViewModel _vm;
  late final JadwalPiketRepository _repo;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _repo = context.read<JadwalPiketRepository>();
    _vm = JadwalViewModel(_repo)..load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(pesan)),
    );
  }

  Future<void> _tambah() async {
    final hasil = await showJadwalForm(context, tanggalAwal: _vm.tanggalDipilih);
    if (hasil == null || !mounted) return;
    _vm.tambah(
      namaPenghuni: hasil.nama,
      nomorKamar: hasil.kamar,
      tanggal: hasil.tanggal,
    );
    _snack('Jadwal ${hasil.nama} ditambahkan');
  }

  Future<void> _ubah(JadwalPiket j) async {
    final hasil = await showJadwalForm(context, awal: j);
    if (hasil == null || !mounted) return;
    _vm.ubah(
      j.id,
      namaPenghuni: hasil.nama,
      nomorKamar: hasil.kamar,
      tanggal: hasil.tanggal,
    );
    _snack('Jadwal ${hasil.nama} diperbarui');
  }

  Future<void> _hapus(JadwalPiket j) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text(
          'Jadwal piket ${j.namaPenghuni} pada ${tanggalLengkap(j.tanggal)} '
          'akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    _vm.hapus(j.id);
    _snack('Jadwal ${j.namaPenghuni} dihapus');
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isAdmin = context.watch<UserSession>().user.role == UserRole.admin;
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, _repo]),
      builder: (context, _) {
        if (!_vm.hasLoaded) {
          if (_vm.error != null && !_vm.isLoading) {
            return ErrorView(message: _vm.error!, onRetry: _vm.load);
          }
          return const ShimmerList(count: 5, height: 80);
        }
        final dipilih = _vm.tanggalDipilih;
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: isAdmin
              ? FloatingActionButton.extended(
                  onPressed: _tambah,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah'),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: dipilih == null
                    ? KeyedSubtree(
                        key: const ValueKey('kalender'),
                        child: _kalender(),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('panel'),
                        child: _panelTanggal(dipilih, isAdmin),
                      ),
              ),
              if (dipilih == null) ...[
                const SizedBox(height: 20),
                const SectionTitle('Daftar Penghuni Piket'),
                const SizedBox(height: 8),
                if (_vm.semua.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada jadwal piket.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                else
                  for (var i = 0; i < _vm.semua.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                        child: _JadwalCard(
                          jadwal: _vm.semua[i],
                          isAdmin: isAdmin,
                          onEdit: () => _ubah(_vm.semua[i]),
                          onHapus: () => _hapus(_vm.semua[i]),
                        ),
                      ),
                    ),
              ],
              const SizedBox(height: 8),
              const _KasInfoCard(),
            ],
          ),
        );
      },
    );
  }

  Widget _kalender() {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: TableCalendar<JadwalPiket>(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2035, 12, 31),
        focusedDay: _vm.fokus,
        startingDayOfWeek: StartingDayOfWeek.monday,
        availableCalendarFormats: const {CalendarFormat.month: 'Bulan'},
        daysOfWeekHeight: 28,
        selectedDayPredicate: (d) =>
            _vm.tanggalDipilih != null && isSameDay(_vm.tanggalDipilih, d),
        eventLoader: _vm.eventsFor,
        onDaySelected: (selected, _) => _vm.pilih(selected),
        onPageChanged: _vm.setFokus,
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
        ),
        calendarStyle: const CalendarStyle(
          markersMaxCount: 1,
          markerDecoration: BoxDecoration(
            color: AppColors.magenta,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppColors.lavender,
            shape: BoxShape.circle,
          ),
          todayTextStyle: TextStyle(
            color: AppColors.magenta,
            fontWeight: FontWeight.w700,
          ),
          selectedDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        calendarBuilders: CalendarBuilders(
          headerTitleBuilder: (context, day) => Center(
            child: Text(
              '${namaBulan[day.month - 1]} ${day.year}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          dowBuilder: (context, day) => Center(
            child: Text(
              Hari.semua[day.weekday - 1].substring(0, 3),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panelTanggal(DateTime tanggal, bool isAdmin) {
    final items = _vm.jadwalDipilih;
    return AppCard(
      gradient: AppColors.softGradient,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tanggalLengkap(tanggal),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: _vm.batalPilih,
                tooltip: 'Tutup dan tampilkan kalender',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada yang piket di tanggal ini.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            for (final j in items)
              InfoTile(
                leading: AvatarInitial(name: j.namaPenghuni),
                title: j.namaPenghuni,
                subtitle: 'Kamar ${j.nomorKamar}',
                trailing: isAdmin
                    ? _AksiAdmin(
                        onEdit: () => _ubah(j),
                        onHapus: () => _hapus(j),
                      )
                    : null,
              ),
        ],
      ),
    );
  }
}

class _AksiAdmin extends StatelessWidget {
  const _AksiAdmin({required this.onEdit, required this.onHapus});

  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onEdit,
          tooltip: 'Ubah',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.edit_rounded,
              size: 20, color: AppColors.magenta),
        ),
        IconButton(
          onPressed: onHapus,
          tooltip: 'Hapus',
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.delete_rounded,
              size: 20, color: Colors.red.shade400),
        ),
      ],
    );
  }
}

class _JadwalCard extends StatelessWidget {
  const _JadwalCard({
    required this.jadwal,
    required this.isAdmin,
    required this.onEdit,
    required this.onHapus,
  });

  final JadwalPiket jadwal;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final j = jadwal;
    final now = DateTime.now();
    final hariIni = j.tanggal.year == now.year &&
        j.tanggal.month == now.month &&
        j.tanggal.day == now.day;
    return AppCard(
      child: Row(
        children: [
          AvatarInitial(name: j.namaPenghuni, size: 52),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.namaPenghuni,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text('Kamar ${j.nomorKamar}',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: hariIni ? AppColors.primary : AppColors.lavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    hariIni
                        ? '${tanggalSingkat(j.tanggal)} • Hari ini'
                        : tanggalSingkat(j.tanggal),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hariIni ? Colors.white : AppColors.magenta,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isAdmin) _AksiAdmin(onEdit: onEdit, onHapus: onHapus),
        ],
      ),
    );
  }
}

class _KasInfoCard extends StatelessWidget {
  const _KasInfoCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      gradient: AppColors.softGradient,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_available_rounded,
              color: AppColors.magenta, size: 30),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Pembayaran kas dilakukan setiap tanggal 1 di awal bulan sebesar '
              'Rp10.000. Jika mengalami keterlambatan pembayaran, silakan '
              'hubungi admin terkait.',
              style: TextStyle(height: 1.4, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
