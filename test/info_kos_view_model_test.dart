import 'package:flutter_test/flutter_test.dart';
import 'package:kozera/data/repositories/info_kos_repository.dart';
import 'package:kozera/data/services/kozera_service.dart';
import 'package:kozera/ui/info_kos/info_kos_view_model.dart';

class _FailingService extends KozeraService {
  const _FailingService();

  @override
  Future<List<Map<String, dynamic>>> fetchInfoKos() =>
      Future.error(Exception('server tidak tersedia'));
}

InfoKosViewModel _buildVm() => InfoKosViewModel(
      InfoKosRepository(const KozeraService(delay: Duration.zero)),
    );

void main() {
  group('InfoKosViewModel', () {
    test('state awal: belum loading, tanpa error, data kosong', () {
      final vm = _buildVm();
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNull);
      expect(vm.semua, isEmpty);
    });

    test('load() mengisi data dan mengatur isLoading', () async {
      final vm = _buildVm();
      final future = vm.load();
      expect(vm.isLoading, isTrue);
      await future;
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNull);
      expect(vm.semua.length, greaterThanOrEqualTo(5));
    });

    test('load() mengisi error jika service gagal', () async {
      final vm = InfoKosViewModel(InfoKosRepository(const _FailingService()));
      await vm.load();
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNotNull);
      expect(vm.semua, isEmpty);
    });

    test('setKategori() memfilter daftar', () async {
      final vm = _buildVm();
      await vm.load();
      vm.setKategori('Pembayaran');
      expect(vm.daftar, isNotEmpty);
      expect(vm.daftar.every((i) => i.kategori == 'Pembayaran'), isTrue);
    });

    test('tambah() menaruh informasi baru di urutan teratas', () async {
      final vm = _buildVm();
      await vm.load();
      final awal = vm.semua.length;
      await vm.tambah(
        judul: 'Info Uji',
        isi: 'Isi informasi untuk pengujian.',
        kategori: 'Pengumuman',
        tipeRespons: 'ya_tidak',
        pembuat: 'Tester',
      );
      expect(vm.semua.length, awal + 1);
      expect(vm.semua.first.judul, 'Info Uji');
    });

    test('beriRespons() menyimpan respons pada informasi', () async {
      final vm = _buildVm();
      await vm.load();
      final id = vm.semua.first.id;
      await vm.beriRespons(id, 'Hadir');
      expect(vm.byId(id)?.respons, 'Hadir');
    });
  });
}
