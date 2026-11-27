import '../../data/repositories/info_kos_repository.dart';
import '../../data/repositories/jadwal_piket_repository.dart';
import '../../data/repositories/kas_repository.dart';
import '../../domain/models/info_kos.dart';
import '../../domain/models/jadwal_piket.dart';
import '../../domain/models/transaksi_kas.dart';
import '../core/loadable_view_model.dart';

/// Beranda menggabungkan data dari beberapa repository:
/// info kos terbaru, jadwal piket hari ini, dan aktivitas kas.
class HomeViewModel extends LoadableViewModel {
  HomeViewModel(this._jadwalRepo, this._kasRepo, this._infoRepo);

  final JadwalPiketRepository _jadwalRepo;
  final KasRepository _kasRepo;
  final InfoKosRepository _infoRepo;

  List<TransaksiKas> _transaksi = const [];

  /// Jadwal piket hari ini (selalu mengikuti perubahan di menu Jadwal).
  List<JadwalPiket> get jadwalHariIni => _jadwalRepo.byTanggal(DateTime.now());

  /// Lima informasi kos terbaru untuk carousel.
  List<InfoKos> get infoTerbaru => _infoRepo.terbaru(5);

  List<TransaksiKas> get transaksi => _transaksi;

  int get pemasukan =>
      _transaksi.where((t) => t.pemasukan).fold(0, (s, t) => s + t.jumlah);
  int get pengeluaran =>
      _transaksi.where((t) => !t.pemasukan).fold(0, (s, t) => s + t.jumlah);
  int get saldo => pemasukan - pengeluaran;

  @override
  Future<void> load() => runLoad(() async {
    final jadwalF = _jadwalRepo.load();
    final kasF = _kasRepo.getTransaksi();
    final infoF = _infoRepo.getInfo();
    await jadwalF;
    _transaksi = await kasF;
    await infoF;
  });
}
