import 'package:flutter_test/flutter_test.dart';
import 'package:kumbel_sudoku/fixtures/sample_puzzles.dart';
import 'package:kumbel_sudoku/models/sudoku_board.dart';
import 'package:kumbel_sudoku/solver/sudoku_solver.dart';


/// Пока метод `solve` не реализован, тесты падают с `UnimplementedError`.
void main() {
  final SudokuSolver solver = const SudokuSolverImpl();

  group('SudokuSolver.solve', () {
    test('решает известную лёгкую головоломку до единственного решения', () {
      final solution = solver.solve(SamplePuzzles.easyPuzzle);
      expect(solution, isNotNull);
      expect(solution, equals(SamplePuzzles.easySolution));
    });

    test('решает известную сложную головоломку корректно', () {
      final solution = solver.solve(SamplePuzzles.hardPuzzle);
      expect(solution, isNotNull);
      expect(solution!.isComplete, isTrue,
          reason: 'Решение должно быть полностью заполнено и валидно.');
      expect(solution, equals(SamplePuzzles.hardSolution));
    });

    test('возвращает ту же доску, если она уже решена', () {
      final solution = solver.solve(SamplePuzzles.solvedBoard);
      expect(solution, equals(SamplePuzzles.solvedBoard));
    });

    test('возвращает null для неразрешимой доски (дубли подсказок)', () {
      final solution = solver.solve(SamplePuzzles.unsolvableBoard);
      expect(solution, isNull);
    });

    test('решение сохраняет все исходные подсказки', () {
      final puzzle = SamplePuzzles.easyPuzzle;
      final solution = solver.solve(puzzle);
      expect(solution, isNotNull);
      for (var r = 0; r < SudokuBoard.size; r++) {
        for (var c = 0; c < SudokuBoard.size; c++) {
          final clue = puzzle.cellAt(r, c);
          if (clue != 0) {
            expect(solution!.cellAt(r, c), clue,
                reason: 'Подсказка в ($r,$c) должна сохраняться.');
          }
        }
      }
    });

    test('решение валидно и полностью заполнено', () {
      final solution = solver.solve(SamplePuzzles.easyPuzzle);
      expect(solution, isNotNull);
      expect(solution!.isComplete, isTrue);
      expect(solution.isValid, isTrue);
    });

    test('пустая доска заполняется в валидное полное решение', () {
      final solution = solver.solve(SudokuBoard.empty());
      expect(solution, isNotNull);
      expect(solution!.isComplete, isTrue);
    });

    test('решает лёгкую головоломку быстрее 2 секунд', () {
      final sw = Stopwatch()..start();
      final solution = solver.solve(SamplePuzzles.easyPuzzle);
      sw.stop();
      expect(solution, isNotNull);
      expect(sw.elapsed.inMilliseconds, lessThan(2000),
          reason: 'Лёгкая головоломка должна решаться сильно быстрее 2 с; '
              'получено ${sw.elapsed}.');
    });

    test('решает сложную головоломку быстрее 2 секунд', () {
      final sw = Stopwatch()..start();
      final solution = solver.solve(SamplePuzzles.hardPuzzle);
      sw.stop();
      expect(solution, isNotNull);
      expect(sw.elapsed.inMilliseconds, lessThan(2000),
          reason: 'Сложная головоломка должна решаться быстрее 2 с; '
              'получено ${sw.elapsed}.');
    });
  });
}
