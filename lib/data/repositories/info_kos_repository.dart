import 'package:flutter/foundation.dart';

import '../../domain/models/info_kos.dart';
import '../services/kozera_service.dart';

/// ChangeNotifier supaya carousel Info Kos di Beranda ikut diperbarui.
class InfoKosRepository extends ChangeNotifier {
  InfoKosRepository(this._service);

  final KozeraService _service;
  List<InfoKos>? _items;

  /// Informasi terbaru dari cache (dipakai carousel Beranda).
  List<InfoKos> terbaru(int jumlah) => (_items ?? const <InfoKos>[]).take(jumlah).toList();

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  Future<List<InfoKos>> getInfo({bool force = false}) async {
    final cached = _items;
    if (cached != null && !force) return List.of(cached);
    final raw = await _service.fetchInfoKos();
    final items = raw.map(InfoKos.fromJson).toList();
    _items = items;
    return List.of(items);
  }

  Future<InfoKos> tambah({
    required String judul,
    required String isi,
    required String kategori,
    required String tipeRespons,
    required String pembuat,
  }) async {
    final items = _items ?? <InfoKos>[];
    final id = items.fold<int>(0, (m, i) => i.id > m ? i.id : m) + 1;
    final now = DateTime.now();
    final info = InfoKos(
      id: id,
      judul: judul,
      isi: isi,
      tanggal: '${now.day} ${_bulan[now.month - 1]} ${now.year}',
      pembuat: pembuat,
      kategori: kategori,
      tipeRespons: tipeRespons,
    );
    _items = [info, ...items];
    notifyListeners();
    return info;
  }

  Future<void> setRespons(int id, String respons) async {
    final items = _items;
    if (items == null) return;
    _items = [
      for (final i in items) i.id == id ? i.copyWith(respons: respons) : i,
    ];
    notifyListeners();
  }
}
