// Mengubah 1500000 menjadi "Rp 1.500.000"
String formatRupiah(double value) {
  final rounded = value.round().toString();
  final withDots = rounded.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp $withDots';
}