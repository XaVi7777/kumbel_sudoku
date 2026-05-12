import '../../models/sudoku_board.dart';

/// **Внутренний компонент — используется только `SudokuGenerator`.**
///
/// Корректный бэктрекинг-солвер, изолированный внутри подсистемы генератора,
/// чтобы генератор мог производить головоломки с единственным решением, не
/// завися от реализации публичного [SudokuSolver].
///
/// Не импортируйте этот файл из других мест проекта. Реализация задания
/// выполняется только в `lib/solver/sudoku_solver.dart` против контракта
/// [SudokuSolver].
class InternalSudokuSolver {
  const InternalSudokuSolver();

  /// Tries to solve [puzzle]. Returns the underlying grid on success, null
  /// otherwise. Operates on raw matrices for speed.
  List<List<int>>? solve(List<List<int>> grid) {
    final work = _clone(grid);
    if (_solve(work)) return work;
    return null;
  }

  /// Counts distinct solutions, stopping at [limit].
  int countSolutions(List<List<int>> grid, {int limit = 2}) {
    final work = _clone(grid);
    final counter = _Counter(limit: limit);
    _count(work, counter);
    return counter.count;
  }

  bool _solve(List<List<int>> g) {
    final cell = _findEmpty(g);
    if (cell == null) return true;
    final (r, c) = cell;
    for (var v = 1; v <= 9; v++) {
      if (_canPlace(g, r, c, v)) {
        g[r][c] = v;
        if (_solve(g)) return true;
        g[r][c] = 0;
      }
    }
    return false;
  }

  void _count(List<List<int>> g, _Counter counter) {
    if (counter.isFull) return;
    final cell = _findEmpty(g);
    if (cell == null) {
      counter.count++;
      return;
    }
    final (r, c) = cell;
    for (var v = 1; v <= 9; v++) {
      if (counter.isFull) return;
      if (_canPlace(g, r, c, v)) {
        g[r][c] = v;
        _count(g, counter);
        g[r][c] = 0;
      }
    }
  }

  (int, int)? _findEmpty(List<List<int>> g) {
    for (var r = 0; r < SudokuBoard.size; r++) {
      for (var c = 0; c < SudokuBoard.size; c++) {
        if (g[r][c] == 0) return (r, c);
      }
    }
    return null;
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

  List<List<int>> _clone(List<List<int>> g) => List<List<int>>.generate(
      SudokuBoard.size, (r) => List<int>.from(g[r], growable: false),
      growable: false);
}

class _Counter {
  _Counter({required this.limit});
  final int limit;
  int count = 0;
  bool get isFull => count >= limit;
}
