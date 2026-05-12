import 'package:flutter/material.dart';

import 'ui/sudoku_screen.dart';

void main() {
  runApp(const KumbelSudokuApp());
}

class KumbelSudokuApp extends StatelessWidget {
  const KumbelSudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kumbel Sudoku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const SudokuScreen(),
    );
  }
}
