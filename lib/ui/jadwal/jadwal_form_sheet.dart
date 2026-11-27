import 'package:flutter/material.dart';

import '../../domain/models/jadwal_piket.dart';
import '../core/format.dart';

typedef JadwalInput = ({String nama, String kamar, DateTime tanggal});

/// Form tambah/ubah jadwal piket (bottom sheet). Hanya untuk admin.
Future<JadwalInput?> showJadwalForm(
  BuildContext context, {
  JadwalPiket? awal,
  DateTime? tanggalAwal,
}) {
  return showModalBottomSheet<JadwalInput>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _JadwalForm(awal: awal, tanggalAwal: tanggalAwal),
  );
}

class _JadwalForm extends StatefulWidget {
  const _JadwalForm({this.awal, this.tanggalAwal});

  final JadwalPiket? awal;
  final DateTime? tanggalAwal;

  @override
  State<_JadwalForm> createState() => _JadwalFormState();
}

class _JadwalFormState extends State<_JadwalForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _kamar;
  late DateTime _tanggal;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.awal?.namaPenghuni ?? '');
    _kamar = TextEditingController(text: widget.awal?.nomorKamar ?? '');
    _tanggal = widget.awal?.tanggal ?? widget.tanggalAwal ?? DateTime.now();
  }

  @override
  void dispose() {
    _nama.dispose();
    _kamar.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop<JadwalInput>((
      nama: _nama.text.trim(),
      kamar: _kamar.text.trim(),
      tanggal: DateTime(_tanggal.year, _tanggal.month, _tanggal.day),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ubah = widget.awal != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ubah ? 'Ubah Jadwal Piket' : 'Tambah Jadwal Piket',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama penghuni'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kamar,
              decoration: const InputDecoration(labelText: 'Nomor kamar'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nomor kamar wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pilihTanggal,
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(tanggalLengkap(_tanggal)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _simpan,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(ubah ? 'Simpan perubahan' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
