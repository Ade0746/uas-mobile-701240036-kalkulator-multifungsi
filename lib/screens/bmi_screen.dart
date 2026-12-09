import 'package:flutter/material.dart';
import '../widgets/theme_toggle_button.dart';
import '../utils/save_helper.dart';
class BmiScreen extends StatefulWidget {
  const BmiScreen({super.key});

  @override
  State<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends State<BmiScreen> {
  final weightController = TextEditingController();
  final heightController = TextEditingController();

  double? bmi;
  String category = '';
  Color categoryColor = Colors.grey;
  String? error;
  String calcInput = ''; // input yang dipakai saat Hitung ditekan

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }

  // Menerima "65,5" maupun "65.5"
  double? parseNumber(String text) {
    return double.tryParse(text.replaceAll(',', '.').trim());
  }

  void calculateBmi() {
    FocusScope.of(context).unfocus(); // tutup keyboard

    final weight = parseNumber(weightController.text);
    final height = parseNumber(heightController.text);

    if (weight == null || height == null || weight <= 0 || height <= 0) {
      setState(() {
        bmi = null;
        error = 'Isi berat dan tinggi badan dengan angka yang valid.';
      });
      return;
    }

    final meter = height / 100;
    final value = weight / (meter * meter);

    String cat;
    Color color;
    if (value < 18.5) {
      cat = 'Kurus';
      color = Colors.blue;
    } else if (value < 25) {
      cat = 'Normal';
      color = Colors.green;
    } else if (value < 30) {
      cat = 'Berat badan berlebih';
      color = Colors.orange;
    } else {
      cat = 'Obesitas';
      color = Colors.red;
    }

        setState(() {
      error = null;
      bmi = value;
      category = cat;
      categoryColor = color;
      calcInput =
          'Berat ${weightController.text.trim()} kg, tinggi ${heightController.text.trim()} cm';
    });
  }

  void reset() {
    weightController.clear();
    heightController.clear();
    setState(() {
      bmi = null;
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text('Kalkulator BMI'),
  actions: const [ThemeToggleButton()],
),      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Berat badan',
                suffixText: 'kg',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: heightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tinggi badan',
                suffixText: 'cm',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: calculateBmi,
                    child: const Text('Hitung'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: reset,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            if (bmi != null)
              Card(
                color: categoryColor.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text('BMI kamu'),
                      Text(
                        bmi!.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: categoryColor,
                        ),
                      ),
                                            const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => saveToRecords(
                          context,
                          type: 'BMI',
                          title: 'Hitung BMI',
                          detail: calcInput,
                          result: '${bmi!.toStringAsFixed(1)} ($category)',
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