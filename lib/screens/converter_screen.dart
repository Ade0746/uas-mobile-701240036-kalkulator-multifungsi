import 'package:flutter/material.dart';
import '../widgets/theme_toggle_button.dart';
import '../utils/save_helper.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  // Satuan linear: nilai = berapa banyak satuan dasar dalam 1 satuan ini.
  // Panjang dasar: meter, Berat dasar: gram, Waktu dasar: detik.
  static const Map<String, Map<String, double>> units = {
    'Panjang': {
      'Kilometer': 1000,
      'Meter': 1,
      'Sentimeter': 0.01,
      'Milimeter': 0.001,
      'Inci': 0.0254,
      'Mil': 1609.344,
    },
    'Berat': {
      'Kilogram': 1000,
      'Gram': 1,
      'Miligram': 0.001,
      'Ons': 100, // ons di Indonesia = 100 gram
      'Pon': 453.59237,
    },
    'Waktu': {
      'Hari': 86400,
      'Jam': 3600,
      'Menit': 60,
      'Detik': 1,
      'Minggu': 604800,
    },
  };

  // Suhu tidak bisa memakai faktor kali, jadi dibuat khusus
  static const List<String> temperatureUnits = [
    'Celsius',
    'Fahrenheit',
    'Kelvin',
  ];

  static const List<String> categories = ['Panjang', 'Berat', 'Suhu', 'Waktu'];

  final inputController = TextEditingController();

  String category = 'Panjang';
  String fromUnit = 'Kilometer';
  String toUnit = 'Meter';

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  List<String> get unitNames {
    if (category == 'Suhu') return temperatureUnits;
    return units[category]!.keys.toList();
  }

  void changeCategory(String newCategory) {
    final names = newCategory == 'Suhu'
        ? temperatureUnits
        : units[newCategory]!.keys.toList();
    setState(() {
      category = newCategory;
      fromUnit = names[0];
      toUnit = names[1];
    });
  }

  void swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
    });
  }

  double? parseNumber(String text) {
    return double.tryParse(text.replaceAll(',', '.').trim());
  }

  double convertTemperature(double value) {
    // Ubah dulu ke Celsius
    double celsius;
    switch (fromUnit) {
      case 'Fahrenheit':
        celsius = (value - 32) * 5 / 9;
        break;
      case 'Kelvin':
        celsius = value - 273.15;
        break;
      default:
        celsius = value;
    }
    // Lalu dari Celsius ke satuan tujuan
    switch (toUnit) {
      case 'Fahrenheit':
        return celsius * 9 / 5 + 32;
      case 'Kelvin':
        return celsius + 273.15;
      default:
        return celsius;
    }
  }

  double convert(double value) {
    if (category == 'Suhu') return convertTemperature(value);
    final table = units[category]!;
    final inBase = value * table[fromUnit]!;
    return inBase / table[toUnit]!;
  }

  String formatResult(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    final text = value
        .toStringAsFixed(6)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
    return text == '-0' ? '0' : text;
  }

  @override
  Widget build(BuildContext context) {
    final input = parseNumber(inputController.text);
    final String? resultText =
        input == null ? null : formatResult(convert(input));

    return Scaffold(
      appBar: AppBar(
  title: const Text('Kalkulator BMI'),
  actions: const [ThemeToggleButton()],
),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pilihan kategori
            Wrap(
              spacing: 8,
              children: categories.map((c) {
                return ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => changeCategory(c),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Input nilai
            TextField(
              controller: inputController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nilai',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Dropdown satuan asal
            DropdownButtonFormField<String>(
              key: ValueKey('$category-from-$fromUnit'),
              initialValue: fromUnit,
              decoration: const InputDecoration(
                labelText: 'Dari',
                border: OutlineInputBorder(),
              ),
              items: unitNames
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => fromUnit = value);
              },
            ),
            const SizedBox(height: 8),

            // Tombol tukar
            Center(
              child: IconButton.filledTonal(
                onPressed: swapUnits,
                icon: const Icon(Icons.swap_vert),
                tooltip: 'Tukar satuan',
              ),
            ),
            const SizedBox(height: 8),

            // Dropdown satuan tujuan
            DropdownButtonFormField<String>(
              key: ValueKey('$category-to-$toUnit'),
              initialValue: toUnit,
              decoration: const InputDecoration(
                labelText: 'Ke',
                border: OutlineInputBorder(),
              ),
              items: unitNames
                  .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => toUnit = value);
              },
            ),
            const SizedBox(height: 24),

            // Hasil
            if (resultText != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${inputController.text} $fromUnit =',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          resultText,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(toUnit, style: const TextStyle(fontSize: 20)),
                                            const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => saveToRecords(
                          context,
                          type: 'Konversi',
                          title: 'Konversi $category',
                          detail:
                              '${inputController.text.trim()} $fromUnit ke $toUnit',
                          result: '$resultText $toUnit',
                        ),
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('Simpan ke Catatan'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}