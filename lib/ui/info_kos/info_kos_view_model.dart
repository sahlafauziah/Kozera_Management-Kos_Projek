import '../../data/repositories/info_kos_repository.dart';
import '../../domain/models/info_kos.dart';
import '../core/loadable_view_model.dart';

class InfoKosViewModel extends LoadableViewModel {
  InfoKosViewModel(this._repo);

  final InfoKosRepository _repo;

  List<InfoKos> _semua = const [];
  String _kategori = 'Semua';

  List<InfoKos> get semua => _semua;
  String get kategori => _kategori;
  List<InfoKos> get daftar => _kategori == 'Semua'
      ? _semua
      : _semua.where((i) => i.kategori == _kategori).toList();

  InfoKos? byId(int id) {
    for (final i in _semua) {
      if (i.id == id) return i;
    }
    return null;
  }

  void setKategori(String kategori) {
    _kategori = kategori;
    notifyListeners();
  }

  @override
  Future<void> load() => runLoad(() async {
        _semua = await _repo.getInfo();
      });

  Future<void> tambah({
    required String judul,
    required String isi,
    required String kategori,
    required String tipeRespons,
    required String pembuat,
  }) async {
    await _repo.tambah(
      judul: judul,
      isi: isi,
      kategori: kategori,
      tipeRespons: tipeRespons,
      pembuat: pembuat,
    );
    _semua = await _repo.getInfo();
    notifyListeners();
  }

  Future<void> beriRespons(int id, String respons) async {
    await _repo.setRespons(id, respons);
    _semua = await _repo.getInfo();
    notifyListeners();
  }
}
