import 'dart:math' show Point;

import 'package:flutter/material.dart';

import '../generator/sudoku_generator.dart';
import '../models/difficulty.dart';
import '../models/sudoku_board.dart';
import '../solver/sudoku_solver.dart';
import 'widgets/difficulty_selector.dart';
import 'widgets/sudoku_grid.dart';

class SudokuScreen extends StatefulWidget {
  const SudokuScreen({
    super.key,
    SudokuSolver? solver,
    SudokuGenerator? generator,
  })  : _solver = solver,
        _generator = generator;

  final SudokuSolver? _solver;
  final SudokuGenerator? _generator;

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  late final SudokuSolver _solver = widget._solver ?? const SudokuSolverImpl();
  late final SudokuGenerator _generator = widget._generator ?? SudokuGenerator();

  SudokuBoard _board = SudokuBoard.empty();
  Set<Point<int>> _givenCells = const {};
  Difficulty _difficulty = Difficulty.easy;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onGenerate() {
    try {
      final puzzle = _generator.generate(_difficulty);
      final givens = <Point<int>>{};
      for (var r = 0; r < SudokuBoard.size; r++) {
        for (var c = 0; c < SudokuBoard.size; c++) {
          if (puzzle.cellAt(r, c) != 0) givens.add(Point(r, c));
        }
      }
      setState(() {
        _board = puzzle;
        _givenCells = givens;
      });
    } on UnimplementedError catch (e) {
      _showMessage(e.message ?? 'Generator not implemented yet.');
    } catch (e) {
      _showMessage('Generation failed: $e');
    }
  }

  void _onSolve() {
    try {
      final solution = _solver.solve(_board);
      if (solution == null) {
        _showMessage('This puzzle is unsolvable.');
        return;
      }
      setState(() => _board = solution);
    } on UnimplementedError catch (e) {
      _showMessage(e.message ?? 'Solver not implemented yet.');
    } catch (e) {
      _showMessage('Solving failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kumbel Sudoku')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: DifficultySelector(
                      value: _difficulty,
                      onChanged: (d) => setState(() => _difficulty = d),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SudokuGrid(board: _board, givenCells: _givenCells),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const ValueKey('generate-button'),
                    onPressed: _onGenerate,
                    icon: const Icon(Icons.casino_outlined),
                    label: const Text('Generate Sudoku'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    key: const ValueKey('solve-button'),
                    onPressed: _onSolve,
                    icon: const Icon(Icons.auto_fix_high_outlined),
                    label: const Text('Solve'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
