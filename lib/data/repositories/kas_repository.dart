import '../../domain/models/transaksi_kas.dart';
import '../services/kozera_service.dart';

class KasRepository {
  KasRepository(this._service);

  final KozeraService _service;

  Future<List<TransaksiKas>> getTransaksi() async {
    final raw = await _service.fetchTransaksiKas();
    return raw.map(TransaksiKas.fromJson).toList();
  }
}
