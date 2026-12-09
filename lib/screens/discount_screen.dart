import 'package:flutter/material.dart';
import '../utils/formatter.dart';
import '../widgets/theme_toggle_button.dart';
import '../utils/save_helper.dart';

class DiscountScreen extends StatefulWidget {
  const DiscountScreen({super.key});

  @override
  State<DiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends State<DiscountScreen> {
  final priceController = TextEditingController();
  final discountController = TextEditingController();

  double? finalPrice;
  double? saved;
  String? error;
  String calcInput = '';

  @override
  void dispose() {
    priceController.dispose();
    discountController.dispose();
    super.dispose();
  }

  double? parseNumber(String text) {
    return double.tryParse(text.replaceAll(',', '.').trim());
  }

  void calculateDiscount() {
    FocusScope.of(context).unfocus();

    final price = parseNumber(priceController.text);
    final percent = parseNumber(discountController.text);

    if (price == null || percent == null || price < 0) {
      setState(() {
        finalPrice = null;
        error = 'Isi harga dan diskon dengan angka yang valid.';
      });
      return;
    }
    if (percent < 0 || percent > 100) {
      setState(() {
        finalPrice = null;
        error = 'Diskon harus antara 0 sampai 100 persen.';
      });
      return;
    }

    final discountAmount = price * percent / 100;
        setState(() {
      error = null;
      saved = discountAmount;
      finalPrice = price - discountAmount;
      calcInput =
          'Harga ${formatRupiah(price)}, diskon ${discountController.text.trim()}%';
    });
  }

  void reset() {
    priceController.clear();
    discountController.clear();
    setState(() {
      finalPrice = null;
      saved = null;
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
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
            TextField(
              controller: priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Harga awal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: discountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Diskon',
                suffixText: '%',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: calculateDiscount,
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
            if (finalPrice != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text('Harga akhir'),
                      Text(
                        formatRupiah(finalPrice!),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Kamu hemat ${formatRupiah(saved!)}',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                                            const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => saveToRecords(
                          context,
                          type: 'Diskon',
                          title: 'Hitung diskon',
                          detail: calcInput,
                          result:
                              '${formatRupiah(finalPrice!)} (hemat ${formatRupiah(saved!)})',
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