import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calc_record.dart';
import '../providers/record_provider.dart';

class RecordFormScreen extends StatefulWidget {
  // Data dikirim dari halaman daftar lewat constructor.
  // null = mode tambah, ada isi = mode ubah.
  final CalcRecord? record;

  const RecordFormScreen({super.key, this.record});

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _detail;
  late final TextEditingController _result;
  late final TextEditingController _note;
  late String _type;
  bool _saving = false;

  bool get isEdit => widget.record != null;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _title = TextEditingController(text: r?.title ?? '');
    _detail = TextEditingController(text: r?.detail ?? '');
    _result = TextEditingController(text: r?.result ?? '');
    _note = TextEditingController(text: r?.note ?? '');
    _type = r?.type ?? CalcRecord.types.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    _result.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Jalankan semua validator, berhenti kalau ada yang gagal
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final provider = context.read<RecordProvider>();

    final record = CalcRecord(
      id: widget.record?.id,
      type: _type,
      title: _title.text.trim(),
      detail: _detail.text.trim(),
      result: _result.text.trim(),
      note: _note.text.trim(),
      createdAt: widget.record?.createdAt ?? DateTime.now(),
    );

    final ok = isEdit ? await provider.update(record) : await provider.add(record);

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.pop(context, true); // kirim hasil balik ke halaman daftar
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan catatan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Catatan' : 'Tambah Catatan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Judul',
                hintText: 'Contoh: Belanja bulanan',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return 'Judul wajib diisi';
                if (text.length < 3) return 'Judul minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Jenis',
                border: OutlineInputBorder(),
              ),
              items: CalcRecord.types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _detail,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Perhitungan / input (opsional)',
                hintText: 'Contoh: 25000+18000×2',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _result,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Hasil',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Hasil wajib diisi';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              maxLines: 3,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isEdit ? 'Simpan perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}