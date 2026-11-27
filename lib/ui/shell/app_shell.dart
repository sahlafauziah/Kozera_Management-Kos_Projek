import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/tugas_piket_repository.dart';
import '../core/theme/app_theme.dart';
import '../home/home_screen.dart';
import '../info_kos/info_kos_screen.dart';
import '../jadwal/jadwal_screen.dart';
import '../profile/profile_screen.dart';

/// Cangkang aplikasi: satu NavigationBar dengan 4 halaman
/// (Beranda, Jadwal, Info Kos, Profil).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final tugasRepo = context.read<TugasPiketRepository>();
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onNavigate: _go),
          const JadwalScreen(),
          const InfoKosScreen(),
          const ProfileScreen(),
        ],
      ),
      // Badge tab Jadwal ikut berubah lewat TugasPiketRepository.
      bottomNavigationBar: ListenableBuilder(
        listenable: tugasRepo,
        builder: (context, _) {
          final n = tugasRepo.jumlahBelumSelesai;
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: NavigationBar(
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  selectedIndex: _index,
                  onDestinationSelected: _go,
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Beranda',
                    ),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: n > 0,
                        label: Text('$n'),
                        child: const Icon(Icons.calendar_month_outlined),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: n > 0,
                        label: Text('$n'),
                        child: const Icon(Icons.calendar_month_rounded),
                      ),
                      label: 'Jadwal',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.campaign_outlined),
                      selectedIcon: Icon(Icons.campaign_rounded),
                      label: 'Info Kos',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profil',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
