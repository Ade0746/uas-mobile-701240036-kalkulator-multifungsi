import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calc_record.dart';
import '../providers/record_provider.dart';
import '../utils/formatter.dart';
import '../widgets/theme_toggle_button.dart';
import 'record_form_screen.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  IconData iconFor(String type) {
    switch (type) {
      case 'Kalkulator':
        return Icons.calculate;
      case 'Konversi':
        return Icons.swap_horiz;
      case 'BMI':
        return Icons.monitor_weight;
      case 'Diskon':
        return Icons.local_offer;
      default:
        return Icons.bookmark;
    }
  }

  // Buka form: record == null berarti tambah, ada isi berarti ubah
  Future<void> openForm(BuildContext context, {CalcRecord? record}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => RecordFormScreen(record: record)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            record == null ? 'Catatan ditambahkan' : 'Catatan diperbarui',
          ),
        ),
      );
    }
  }

  Future<void> confirmDelete(BuildContext context, CalcRecord record) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('"${record.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final success = await context.read<RecordProvider>().remove(record.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Catatan dihapus' : 'Gagal menghapus catatan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecordProvider>();
    final items = provider.items;

    Widget body;
    if (provider.loading) {
      // Keadaan memuat
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      // Keadaan galat
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: provider.load,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    } else if (items.isEmpty) {
      // Keadaan kosong
      body = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Belum ada catatan'),
            Text(
              'Ketuk tombol + untuk menambah',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final r = items[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(iconFor(r.type))),
              title: Text(
                r.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (r.detail.isNotEmpty) Text(r.detail),
                  Text(
                    '= ${r.result}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${r.type} • ${formatDate(r.createdAt)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              trailing: IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => confirmDelete(context, r),
              ),
              onTap: () => openForm(context, record: r),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan'),
        actions: const [ThemeToggleButton()],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah catatan',
        onPressed: () => openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}