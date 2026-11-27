import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/info_kos.dart';
import '../core/theme/app_theme.dart';
import '../core/user_session.dart';
import '../core/widgets/press_scale.dart';
import 'info_kos_view_model.dart';

class InfoKosFormScreen extends StatefulWidget {
  const InfoKosFormScreen({super.key, required this.vm});

  final InfoKosViewModel vm;

  @override
  State<InfoKosFormScreen> createState() => _InfoKosFormScreenState();
}

class _InfoKosFormScreenState extends State<InfoKosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _isi = TextEditingController();
  String _kategori = InfoKos.kategoriList.first;
  String _tipe = 'none';
  bool _saving = false;

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final pembuat = context.read<UserSession>().user.nama;
    final judul = _judul.text.trim();
    await widget.vm.tambah(
      judul: judul,
      isi: _isi.text.trim(),
      kategori: _kategori,
      tipeRespons: _tipe,
      pembuat: pembuat,
    );
    if (!mounted) return;
    Navigator.of(context).pop(judul);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Informasi Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _judul,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _isi,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Isi informasi',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Isi minimal 10 karakter'
                  : null,
            ),
            const SizedBox(height: 20),
            const Text('Kategori',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final k in InfoKos.kategoriList)
                  ChoiceChip(
                    label: Text(k),
                    selected: _kategori == k,
                    selectedColor: AppColors.pinkSoft,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _kategori = k),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Interaksi respons',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in InfoKos.tipeResponsLabel.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _tipe == e.key,
                    selectedColor: AppColors.pinkSoft,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _tipe = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Center(
              child: _saving
                  ? const CircularProgressIndicator()
                  : GradientButton(
                      label: 'Publikasikan',
                      icon: Icons.send_rounded,
                      onTap: _submit,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
