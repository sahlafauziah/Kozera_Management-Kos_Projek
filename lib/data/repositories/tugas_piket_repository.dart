import 'package:flutter/foundation.dart';

import '../../domain/models/tugas_piket.dart';
import '../services/kozera_service.dart';

/// Repository data aksi berupa ChangeNotifier supaya Beranda dan badge
/// tab Checklist ikut berubah ketika item dicentang.
class TugasPiketRepository extends ChangeNotifier {
  TugasPiketRepository(this._service);

  final KozeraService _service;

  List<TugasPiket> _tugas = [];
  bool _loaded = false;
  Future<void>? _loading;

  List<TugasPiket> get semua => List.unmodifiable(_tugas);
  List<TugasPiket> get belumSelesai =>
      _tugas.where((t) => !t.selesai).toList();
  List<TugasPiket> get selesai => _tugas.where((t) => t.selesai).toList();
  int get jumlahBelumSelesai => _tugas.where((t) => !t.selesai).length;

  /// Memuat data sekali saja (dipanggil Beranda dan Checklist).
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
    final raw = await _service.fetchTugasPiket();
    _tugas = raw.map(TugasPiket.fromJson).toList();
    _loaded = true;
    notifyListeners();
  }

  void setSelesai(int id, bool value) {
    _tugas = [
      for (final t in _tugas) t.id == id ? t.copyWith(selesai: value) : t,
    ];
    notifyListeners();
  }
}
