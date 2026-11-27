import '../../data/repositories/tugas_piket_repository.dart';
import '../../domain/models/tugas_piket.dart';
import '../core/loadable_view_model.dart';

class ChecklistViewModel extends LoadableViewModel {
  ChecklistViewModel(this._repo);

  final TugasPiketRepository _repo;

  List<TugasPiket> get belumSelesai => _repo.belumSelesai;
  List<TugasPiket> get selesai => _repo.selesai;
  int get total => _repo.semua.length;

  @override
  Future<void> load() => runLoad(() => _repo.load());

  void toggle(int id, bool value) => _repo.setSelesai(id, value);
}
