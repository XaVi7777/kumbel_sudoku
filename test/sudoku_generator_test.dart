import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kumbel_sudoku/generator/sudoku_generator.dart';
import 'package:kumbel_sudoku/models/difficulty.dart';
import 'package:kumbel_sudoku/models/sudoku_board.dart';

import 'support/reference_solver.dart';

/// Тесты прогоняются против рабочего [SudokuGenerator]. Для проверки
/// результата используется эталонный солвер из `test/support/`, чтобы
/// тесты генератора были независимы от реализации [SudokuSolver].
void main() {
  const referenceSolver = ReferenceSudokuSolver();

  SudokuGenerator newGenerator([int? seed]) =>
      SudokuGenerator(random: Random(seed ?? 42));

  for (final difficulty in Difficulty.values) {
    group('SudokuGenerator.generate(${difficulty.label})', () {
      test('returns a 9x9 board with values in 0..9', () {
        final puzzle = newGenerator().generate(difficulty);
        for (var r = 0; r < SudokuBoard.size; r++) {
          for (var c = 0; c < SudokuBoard.size; c++) {
            final v = puzzle.cellAt(r, c);
            expect(v, inInclusiveRange(0, 9));
          }
        }
      });

      test('returned board respects Sudoku rules (isValid)', () {
        final puzzle = newGenerator().generate(difficulty);
        expect(puzzle.isValid, isTrue);
      });

      test('returned board is solvable', () {
        final puzzle = newGenerator().generate(difficulty);
        final solution = referenceSolver.solve(puzzle);
        expect(solution, isNotNull);
        expect(solution!.isComplete, isTrue);
      });

      test('returned board has exactly one solution (uniqueness)', () {
        final puzzle = newGenerator().generate(difficulty);
        final count = referenceSolver.countSolutions(puzzle, limit: 2);
        expect(count, 1,
            reason:
                'A well-formed Sudoku puzzle must have exactly one solution.');
      });

      test('clue count matches the difficulty band', () {
        final puzzle = newGenerator().generate(difficulty);
        final clues = puzzle.filledCount;
        final target = difficulty.targetClueCount;
        final tolerance = difficulty.clueTolerance;
        expect(
          clues,
          inInclusiveRange(target - tolerance, target + tolerance),
          reason:
              'Expected ~$target ± $tolerance clues for ${difficulty.label}, got $clues.',
        );
      });
    });
  }

  test('two generations with different seeds produce different puzzles', () {
    final a = newGenerator(1).generate(Difficulty.easy);
    final b = newGenerator(2).generate(Difficulty.easy);
    expect(a, isNot(equals(b)),
        reason: 'Generator must use the provided Random source.');
  });
}
