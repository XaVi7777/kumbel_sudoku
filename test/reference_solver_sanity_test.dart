import 'package:flutter_test/flutter_test.dart';
import 'package:kumbel_sudoku/fixtures/sample_puzzles.dart';
import 'package:kumbel_sudoku/models/sudoku_board.dart';

import 'support/reference_solver.dart';

/// Проверяет, что эталонный солвер (используется тестами генератора) сам
/// корректен на тех же фикстурах, на которых проверяется решатель из задания.
///
/// К заданию отношения не имеет — оберегает `test/support/reference_solver.dart`
/// от тихих регрессий.
void main() {
  const solver = ReferenceSudokuSolver();

  test('reference solver solves the easy puzzle to easySolution', () {
    expect(solver.solve(SamplePuzzles.easyPuzzle),
        equals(SamplePuzzles.easySolution));
  });

  test('reference solver solves the hard puzzle to hardSolution', () {
    expect(solver.solve(SamplePuzzles.hardPuzzle),
        equals(SamplePuzzles.hardSolution));
  });

  test('reference solver returns null for an unsolvable board', () {
    expect(solver.solve(SamplePuzzles.unsolvableBoard), isNull);
  });

  test('reference solver finds exactly one solution to the easy puzzle', () {
    expect(solver.countSolutions(SamplePuzzles.easyPuzzle, limit: 2), 1);
  });

  test('reference solver finds exactly one solution to the hard puzzle', () {
    expect(solver.countSolutions(SamplePuzzles.hardPuzzle, limit: 2), 1);
  });

  test('reference solver fills an empty board into a complete valid one', () {
    final solution = solver.solve(SudokuBoard.empty());
    expect(solution, isNotNull);
    expect(solution!.isComplete, isTrue);
  });
}
