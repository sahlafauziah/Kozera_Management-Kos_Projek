import 'package:flutter_test/flutter_test.dart';
import 'package:kozera/data/repositories/jadwal_piket_repository.dart';
import 'package:kozera/data/services/kozera_service.dart';
import 'package:kozera/ui/jadwal/jadwal_view_model.dart';

JadwalViewModel _buildVm() => JadwalViewModel(
      JadwalPiketRepository(const KozeraService(delay: Duration.zero)),
    );

void main() {
  group('JadwalViewModel', () {
    test('load() mengisi semua jadwal', () async {
      final vm = _buildVm();
      await vm.load();
      expect(vm.error, isNull);
      expect(vm.semua, isNotEmpty);
    });

    test('tanpa tanggal dipilih, daftar menampilkan semua', () async {
      final vm = _buildVm();
      await vm.load();
      expect(vm.tanggalDipilih, isNull);
      expect(vm.jadwalDipilih, isEmpty);
    });

    test('pilih() menyaring jadwal pada tanggal itu', () async {
      final vm = _buildVm();
      await vm.load();
      final contoh = vm.semua.first;
      vm.pilih(contoh.tanggal);
      expect(vm.jadwalDipilih, isNotEmpty);
      expect(
        vm.jadwalDipilih.every((j) =>
            j.tanggal.year == contoh.tanggal.year &&
            j.tanggal.month == contoh.tanggal.month &&
            j.tanggal.day == contoh.tanggal.day),
        isTrue,
      );
    });

    test('pilih() tanggal yang sama lagi membatalkan pilihan', () async {
      final vm = _buildVm();
      await vm.load();
      final tanggal = vm.semua.first.tanggal;
      vm.pilih(tanggal);
      vm.pilih(tanggal);
      expect(vm.tanggalDipilih, isNull);
    });

    test('tambah() menambah jadwal baru', () async {
      final vm = _buildVm();
      await vm.load();
      final awal = vm.semua.length;
      vm.tambah(
        namaPenghuni: 'Sahla',
        nomorKamar: '301',
        tanggal: DateTime(2030, 1, 15),
      );
      expect(vm.semua.length, awal + 1);
      expect(vm.eventsFor(DateTime(2030, 1, 15)).single.namaPenghuni, 'Sahla');
    });

    test('ubah() mengganti data jadwal', () async {
      final vm = _buildVm();
      await vm.load();
      final id = vm.semua.first.id;
      vm.ubah(
        id,
        namaPenghuni: 'Nama Baru',
        nomorKamar: '999',
        tanggal: DateTime(2030, 2, 1),
      );
      final j = vm.semua.firstWhere((j) => j.id == id);
      expect(j.namaPenghuni, 'Nama Baru');
      expect(j.nomorKamar, '999');
      expect(j.tanggal, DateTime(2030, 2, 1));
    });

    test('hapus() menghilangkan jadwal', () async {
      final vm = _buildVm();
      await vm.load();
      final awal = vm.semua.length;
      final id = vm.semua.first.id;
      vm.hapus(id);
      expect(vm.semua.length, awal - 1);
      expect(vm.semua.any((j) => j.id == id), isFalse);
    });
  });
}
