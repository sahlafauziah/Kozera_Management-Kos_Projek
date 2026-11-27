import 'package:flutter/foundation.dart';

import '../../domain/models/jadwal_piket.dart';
import '../services/kozera_service.dart';

/// Repository jadwal piket. Berupa ChangeNotifier supaya Beranda ikut
/// berubah ketika admin menambah, mengubah, atau menghapus jadwal.
class JadwalPiketRepository extends ChangeNotifier {
  JadwalPiketRepository(this._service);

  final KozeraService _service;

  List<JadwalPiket> _items = [];
  bool _loaded = false;
  Future<void>? _loading;

  /// Semua jadwal, terurut berdasarkan tanggal lalu nama.
  List<JadwalPiket> get semua => List.unmodifiable(_items);

  Future<void> load({bool force = false}) {
    if (_loaded && !force) return Future.value();
    final existing = _loading;
    if (existing != null) return existing;
    final future = _fetch().whenComplete(() {
      _loading = null;
    });
    _loading = future;
    return future;
  }

  Future<void> _fetch() async {
    final raw = await _service.fetchJadwalPiket();
    _items = raw.map(JadwalPiket.fromJson).toList();
    _urutkan();
    _loaded = true;
    notifyListeners();
  }

  Future<List<JadwalPiket>> getJadwal() async {
    await load();
    return semua;
  }

  static bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<JadwalPiket> byTanggal(DateTime tanggal) =>
      _items.where((j) => _sama(j.tanggal, tanggal)).toList();

  void _urutkan() {
    _items.sort((a, b) {
      final c = a.tanggal.compareTo(b.tanggal);
      return c != 0 ? c : a.namaPenghuni.compareTo(b.namaPenghuni);
    });
  }

  void tambah({
    required String namaPenghuni,
    required String nomorKamar,
    required DateTime tanggal,
  }) {
    final id = _items.fold<int>(0, (m, j) => j.id > m ? j.id : m) + 1;
    _items = [
      ..._items,
      JadwalPiket(
        id: id,
        namaPenghuni: namaPenghuni,
        nomorKamar: nomorKamar,
        tanggal: DateTime(tanggal.year, tanggal.month, tanggal.day),
      ),
    ];
    _urutkan();
    notifyListeners();
  }

  void ubah(
    int id, {
    required String namaPenghuni,
    required String nomorKamar,
    required DateTime tanggal,
  }) {
    _items = [
      for (final j in _items)
        j.id == id
            ? j.copyWith(
                namaPenghuni: namaPenghuni,
                nomorKamar: nomorKamar,
                tanggal: DateTime(tanggal.year, tanggal.month, tanggal.day),
              )
            : j,
    ];
    _urutkan();
    notifyListeners();
  }

  void hapus(int id) {
    _items = _items.where((j) => j.id != id).toList();
    notifyListeners();
  }
}
