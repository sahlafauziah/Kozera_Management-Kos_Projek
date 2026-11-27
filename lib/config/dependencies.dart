import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/info_kos_repository.dart';
import '../data/repositories/jadwal_piket_repository.dart';
import '../data/repositories/kas_repository.dart';
import '../data/repositories/tugas_piket_repository.dart';
import '../data/services/kozera_service.dart';
import '../ui/core/user_session.dart';

/// Mendaftarkan Service dan semua Repository.
/// Diambil di View dengan `context.read<T>()`.
List<SingleChildWidget> buildProviders() => [
      Provider<KozeraService>(create: (_) => const KozeraService()),
      // ChangeNotifier: Beranda ikut berubah saat admin mengubah jadwal.
      ChangeNotifierProvider<JadwalPiketRepository>(
        create: (c) => JadwalPiketRepository(c.read<KozeraService>()),
      ),
      // ChangeNotifier: Beranda & badge tab Jadwal ikut berubah.
      ChangeNotifierProvider<TugasPiketRepository>(
        create: (c) => TugasPiketRepository(c.read<KozeraService>()),
      ),
      ChangeNotifierProvider<InfoKosRepository>(
        create: (c) => InfoKosRepository(c.read<KozeraService>()),
      ),
      Provider<KasRepository>(
        create: (c) => KasRepository(c.read<KozeraService>()),
      ),
      ChangeNotifierProvider<UserSession>(create: (_) => UserSession()),
    ];
