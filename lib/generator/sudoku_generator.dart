import 'dart:math';

import '../models/difficulty.dart';
import '../models/sudoku_board.dart';
import '_internal/internal_sudoku_solver.dart';

/// Produces uniquely-solvable Sudoku puzzles for a given [Difficulty].
///
/// Algorithm:
///   1. Fill an empty 9×9 grid completely using randomized backtracking.
///   2. Walk every cell in random order and try to clear it. Keep the cell
///      cleared only if the puzzle still has exactly one solution; otherwise
///      restore it. Stop when the puzzle has reached the target clue count
///      for the requested difficulty.
///
/// Файл не входит в задание — генератор уже готов и не требует правок.
class SudokuGenerator {
  SudokuGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  static const _solver = InternalSudokuSolver();

  SudokuBoard generate(Difficulty difficulty) {
    final solved = _generateSolvedGrid();
    final puzzle = _carveClues(solved, difficulty);
    return SudokuBoard(puzzle);
  }

  List<List<int>> _generateSolvedGrid() {
    final grid = List<List<int>>.generate(
      SudokuBoard.size,
      (_) => List<int>.filled(SudokuBoard.size, 0, growable: false),
    );
    if (!_fill(grid)) {
      throw StateError('Failed to generate a solved Sudoku grid.');
    }
    return grid;
  }

  bool _fill(List<List<int>> grid) {
    for (var r = 0; r < SudokuBoard.size; r++) {
      for (var c = 0; c < SudokuBoard.size; c++) {
        if (grid[r][c] != 0) continue;
        final digits = _shuffled([1, 2, 3, 4, 5, 6, 7, 8, 9]);
        for (final v in digits) {
          if (_canPlace(grid, r, c, v)) {
            grid[r][c] = v;
            if (_fill(grid)) return true;
            grid[r][c] = 0;
          }
        }
        return false;
      }
    }
    return true;
  }

  bool _canPlace(List<List<int>> g, int row, int col, int value) {
    for (var i = 0; i < SudokuBoard.size; i++) {
      if (g[row][i] == value) return false;
      if (g[i][col] == value) return false;
    }
    final br = (row ~/ 3) * 3;
    final bc = (col ~/ 3) * 3;
    for (var r = br; r < br + 3; r++) {
      for (var c = bc; c < bc + 3; c++) {
        if (g[r][c] == value) return false;
      }
    }
    return true;
  }

  List<List<int>> _carveClues(List<List<int>> solved, Difficulty difficulty) {
    final puzzle = List<List<int>>.generate(
      SudokuBoard.size,
      (r) => List<int>.from(solved[r], growable: false),
    );
    final target = difficulty.targetClueCount;
    final positions = <Point<int>>[];
    for (var r = 0; r < SudokuBoard.size; r++) {
      for (var c = 0; c < SudokuBoard.size; c++) {
        positions.add(Point(r, c));
      }
    }
    positions.shuffle(_random);

    var clueCount = SudokuBoard.size * SudokuBoard.size;
    for (final p in positions) {
      if (clueCount <= target) break;
      final r = p.x;
      final c = p.y;
      final backup = puzzle[r][c];
      if (backup == 0) continue;
      puzzle[r][c] = 0;
      if (_solver.countSolutions(puzzle, limit: 2) != 1) {
        puzzle[r][c] = backup;
      } else {
        clueCount--;
      }
    }
    return puzzle;
  }

  List<int> _shuffled(List<int> xs) {
    final copy = List<int>.from(xs);
    copy.shuffle(_random);
    return copy;
  }
}
