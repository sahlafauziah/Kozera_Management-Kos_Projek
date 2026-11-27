import 'hari.dart';

/// Data utama: jadwal piket penghuni pada tanggal tertentu.
class JadwalPiket {
  final int id;
  final String namaPenghuni;
  final String nomorKamar;
  final DateTime tanggal;

  const JadwalPiket({
    required this.id,
    required this.namaPenghuni,
    required this.nomorKamar,
    required this.tanggal,
  });

  /// Nama hari diturunkan dari tanggal (Senin..Minggu).
  String get hari => Hari.semua[tanggal.weekday - 1];

  factory JadwalPiket.fromJson(Map<String, dynamic> json) => JadwalPiket(
        id: json['id'] as int,
        namaPenghuni: json['namaPenghuni'] as String,
        nomorKamar: json['nomorKamar'] as String,
        tanggal: DateTime.parse(json['tanggal'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'namaPenghuni': namaPenghuni,
        'nomorKamar': nomorKamar,
        'tanggal': tanggal.toIso8601String(),
      };

  JadwalPiket copyWith({
    String? namaPenghuni,
    String? nomorKamar,
    DateTime? tanggal,
  }) =>
      JadwalPiket(
        id: id,
        namaPenghuni: namaPenghuni ?? this.namaPenghuni,
        nomorKamar: nomorKamar ?? this.nomorKamar,
        tanggal: tanggal ?? this.tanggal,
      );
}
