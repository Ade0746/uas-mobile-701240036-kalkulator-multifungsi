// Mengubah 1500000 menjadi "Rp 1.500.000"
String formatRupiah(double value) {
  final rounded = value.round().toString();
  final withDots = rounded.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp $withDots';
}
// Contoh: 08/12/2026 14:05
String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}