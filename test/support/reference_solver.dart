import 'package:kumbel_sudoku/models/sudoku_board.dart';

/// Эталонный бэктрекинг-солвер, используемый **только тестами**. Нужен,
/// чтобы тесты генератора могли независимо проверять его вывод (валидность,
/// разрешимость, уникальность), не завися от реализации публичного
/// [SudokuSolver].
///
/// Не редактируйте этот файл — он не входит в задание.
class ReferenceSudokuSolver {
  const ReferenceSudokuSolver();

  SudokuBoard? solve(SudokuBoard puzzle) {
    if (!puzzle.isValid) return null;
    final grid = puzzle.toRows();
    if (_solve(grid)) {
      return SudokuBoard(grid);
    }
    return null;
  }

  int countSolutions(SudokuBoard puzzle, {int limit = 2}) {
    if (!puzzle.isValid) return 0;
    final grid = puzzle.toRows();
    final counter = _SolutionCounter(limit: limit);
    _count(grid, counter);
    return counter.count;
  }

  bool _solve(List<List<int>> grid) {
    final cell = _findEmpty(grid);
    if (cell == null) return true;
    final (r, c) = cell;
    for (var v = 1; v <= 9; v++) {
      if (_canPlace(grid, r, c, v)) {
        grid[r][c] = v;
        if (_solve(grid)) return true;
        grid[r][c] = 0;
      }
    }
    return false;
  }

  void _count(List<List<int>> grid, _SolutionCounter counter) {
    if (counter.isFull) return;
    final cell = _findEmpty(grid);
    if (cell == null) {
      counter.count++;
      return;
    }
    final (r, c) = cell;
    for (var v = 1; v <= 9; v++) {
      if (counter.isFull) return;
      if (_canPlace(grid, r, c, v)) {
        grid[r][c] = v;
        _count(grid, counter);
        grid[r][c] = 0;
      }
    }
  }

  (int, int)? _findEmpty(List<List<int>> grid) {
    for (var r = 0; r < SudokuBoard.size; r++) {
      for (var c = 0; c < SudokuBoard.size; c++) {
        if (grid[r][c] == 0) return (r, c);
      }
    }
    return null;
  }

  bool _canPlace(List<List<int>> grid, int row, int col, int value) {
    for (var i = 0; i < SudokuBoard.size; i++) {
      if (grid[row][i] == value) return false;
      if (grid[i][col] == value) return false;
    }
    final br = (row ~/ 3) * 3;
    final bc = (col ~/ 3) * 3;
    for (var r = br; r < br + 3; r++) {
      for (var c = bc; c < bc + 3; c++) {
        if (grid[r][c] == value) return false;
      }
    }
    return true;
  }
}

class _SolutionCounter {
  _SolutionCounter({required this.limit});
  final int limit;
  int count = 0;
  bool get isFull => count >= limit;
}
