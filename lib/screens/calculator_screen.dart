import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import '../widgets/calc_button.dart';
import 'package:provider/provider.dart';
import '../providers/history_provider.dart';
import '../widgets/theme_toggle_button.dart';
import 'history_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String expression = '';
  String result = '0';

  final List<String> buttons = [
    'C', '⌫', '%', '÷',
    '7', '8', '9', '×',
    '4', '5', '6', '-',
    '1', '2', '3', '+',
    '0', '.', '=',
  ];

  // Operator matematika (tanpa % dan =)
  final List<String> mathOperators = ['÷', '×', '-', '+'];

  // Dipakai untuk pewarnaan tombol
  bool isOperator(String label) {
    return ['÷', '×', '-', '+', '%', '='].contains(label);
  }

  bool endsWithOperator() {
    return expression.isNotEmpty &&
        mathOperators.contains(expression[expression.length - 1]);
  }

  void onButtonPressed(String label) {
    setState(() {
      if (label == 'C') {
        expression = '';
        result = '0';
      } else if (label == '⌫') {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
        }
      } else if (label == '=') {
        calculate();
      } else if (label == '.') {
        addDecimal();
      } else if (label == '%') {
        addPercent();
      } else if (mathOperators.contains(label)) {
        addOperator(label);
      } else {
        // angka
        expression += label;
      }
    });
  }

  void addOperator(String op) {
    if (expression.isEmpty) {
      // Di awal hanya boleh minus (untuk bilangan negatif)
      if (op == '-') expression = '-';
      return;
    }
    if (endsWithOperator()) {
      // Jangan ada dua operator berurutan: ganti operator terakhir
      if (expression.length == 1) return; // contoh: hanya "-"
      expression = expression.substring(0, expression.length - 1) + op;
    } else {
      expression += op;
    }
  }

  void addPercent() {
    if (expression.isEmpty) return;
    final last = expression[expression.length - 1];
    // % hanya boleh setelah angka
    if (RegExp(r'[0-9]').hasMatch(last)) {
      expression += '%';
    }
  }

  void addDecimal() {
    // Ambil angka terakhir (bagian setelah operator terakhir)
    final parts = expression.split(RegExp(r'[÷×\-+%]'));
    final lastNumber = parts.isEmpty ? '' : parts.last;

    if (lastNumber.contains('.')) return; // titik ganda tidak boleh
    if (lastNumber.isEmpty) {
      expression += '0.'; // "." di awal angka jadi "0."
    } else {
      expression += '.';
    }
  }

  void calculate() {
    if (expression.isEmpty) return;

    // Buang operator di akhir, contoh "5+" jadi "5"
    String exp = expression;
    while (exp.isNotEmpty && mathOperators.contains(exp[exp.length - 1])) {
      exp = exp.substring(0, exp.length - 1);
    }
    if (exp.isEmpty) return;

    // Ubah simbol tampilan menjadi simbol yang dimengerti package
    exp = exp
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('%', '/100');

    try {

final parsed = GrammarParser().parse(exp);
final double value =
    RealEvaluator(ContextModel()).evaluate(parsed).toDouble();
            if (value.isNaN || value.isInfinite) {
        result = 'Error';
      } else {
        result = formatResult(value);
        // Simpan ke riwayat (hanya kalau berhasil dihitung)
        context.read<HistoryProvider>().add(expression, result);
      }
    } catch (e) {
      result = 'Error';
    }
  }

  String formatResult(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString(); // 14.0 jadi 14
    }
    // Batasi 8 digit desimal dan buang nol di belakang
    return value
        .toStringAsFixed(8)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            appBar: AppBar(
        title: const Text('Kalkulator'),
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () async {
              final selected = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
              // Kalau user mengetuk salah satu riwayat, pakai hasilnya
              if (selected != null) {
                setState(() {
                  expression = selected;
                  result = selected;
                });
              }
            },
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    expression,
                    style: const TextStyle(fontSize: 28, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      result,
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: GridView.builder(
                itemCount: buttons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                ),
                itemBuilder: (context, index) {
                  final label = buttons[index];
                  return CalcButton(
                    label: label,
                    color: isOperator(label)
                    ? Colors.orange
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                    textColor: isOperator(label)
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                    onTap: () => onButtonPressed(label),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}