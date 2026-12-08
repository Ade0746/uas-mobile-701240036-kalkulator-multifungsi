import 'package:flutter/material.dart';
import 'calculator_screen.dart';
import 'bmi_screen.dart';
import 'discount_screen.dart';
import 'converter_screen.dart';
import 'records_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  final List<Widget> pages = const [
  CalculatorScreen(),
  ConverterScreen(),
  BmiScreen(),
  DiscountScreen(),
  RecordsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga isi tiap halaman saat berpindah tab
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
        },
        destinations: const [
  NavigationDestination(
    icon: Icon(Icons.calculate),
    label: 'Kalkulator',
  ),
  NavigationDestination(
    icon: Icon(Icons.swap_horiz),
    label: 'Konversi',
  ),
  NavigationDestination(
    icon: Icon(Icons.monitor_weight),
    label: 'BMI',
  ),
  NavigationDestination(
    icon: Icon(Icons.local_offer),
    label: 'Diskon',
  ),
  NavigationDestination(
    icon: Icon(Icons.bookmark),
    label: 'Catatan',
  ),
],
      ),
    );
  }
}