import '../../data/repositories/jadwal_piket_repository.dart';
import '../../domain/models/jadwal_piket.dart';
import '../core/loadable_view_model.dart';

class JadwalViewModel extends LoadableViewModel {
  JadwalViewModel(this._repo);

  final JadwalPiketRepository _repo;

  DateTime? _dipilih;
  DateTime _fokus = DateTime.now();

  /// Tanggal yang dipilih di kalender. null = tidak ada yang dipilih.
  DateTime? get tanggalDipilih => _dipilih;
  DateTime get fokus => _fokus;

  List<JadwalPiket> get semua => _repo.semua;

  /// Jadwal pada tanggal yang dipilih (kosong jika tidak ada pilihan).
  List<JadwalPiket> get jadwalDipilih =>
      _dipilih == null ? const [] : _repo.byTanggal(_dipilih!);

  List<JadwalPiket> eventsFor(DateTime day) => _repo.byTanggal(day);

  static bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Memilih tanggal. Memilih tanggal yang sama lagi membatalkan pilihan.
  void pilih(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    _dipilih = (_dipilih != null && _sama(_dipilih!, d)) ? null : d;
    _fokus = d;
    notifyListeners();
  }

  void batalPilih() {
    _dipilih = null;
    notifyListeners();
  }

  void setFokus(DateTime day) {
    _fokus = day;
  }

  @override
  Future<void> load() => runLoad(() => _repo.load());

  void tambah({
    required String namaPenghuni,
    required String nomorKamar,
    required DateTime tanggal,
  }) =>
      _repo.tambah(
        namaPenghuni: namaPenghuni,
        nomorKamar: nomorKamar,
        tanggal: tanggal,
      );

  void ubah(
    int id, {
    required String namaPenghuni,
    required String nomorKamar,
    required DateTime tanggal,
  }) =>
      _repo.ubah(
        id,
        namaPenghuni: namaPenghuni,
        nomorKamar: nomorKamar,
        tanggal: tanggal,
      );

  void hapus(int id) => _repo.hapus(id);
}
