import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calc_record.dart';
import '../providers/record_provider.dart';
import '../utils/formatter.dart';
import '../widgets/theme_toggle_button.dart';
import 'record_form_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedType = 'Semua';

  // 'Semua' + jenis-jenis dari model
  final List<String> _filters = ['Semua', ...CalcRecord.types];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  // Menyaring daftar berdasarkan jenis dan kata kunci
  List<CalcRecord> _filter(List<CalcRecord> all) {
    final q = _query.trim().toLowerCase();
    return all.where((r) {
      final matchType = _selectedType == 'Semua' || r.type == _selectedType;
      final matchQuery = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.detail.toLowerCase().contains(q) ||
          r.result.toLowerCase().contains(q) ||
          r.note.toLowerCase().contains(q);
      return matchType && matchQuery;
    }).toList();
  }

  // record == null berarti tambah, ada isi berarti ubah
  Future<void> openForm({CalcRecord? record}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => RecordFormScreen(record: record)),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            record == null ? 'Catatan ditambahkan' : 'Catatan diperbarui',
          ),
        ),
      );
    }
  }

  Future<void> confirmDelete(CalcRecord record) async {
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
    if (ok != true || !mounted) return;

    final success = await context.read<RecordProvider>().remove(record.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Catatan dihapus' : 'Gagal menghapus catatan'),
      ),
    );
  }

  Widget _buildSearchArea(int shown, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari catatan...',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Menampilkan $shown dari $total catatan',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<CalcRecord> items) {
    if (items.isEmpty) {
      // Ada data, tapi tidak ada yang cocok dengan pencarian/filter
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Tidak ada catatan yang cocok'),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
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
              onPressed: () => confirmDelete(r),
            ),
            onTap: () => openForm(record: r),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecordProvider>();
    final all = provider.items;
    final items = _filter(all);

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
    } else if (all.isEmpty) {
      // Keadaan kosong (belum ada data sama sekali)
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
      body = Column(
        children: [
          _buildSearchArea(items.length, all.length),
          Expanded(child: _buildList(items)),
        ],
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
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}