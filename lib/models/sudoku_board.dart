import 'dart:math' show Point;

/// Immutable 9x9 Sudoku board.
///
/// Cells store integers `0..9`, where `0` means empty.
/// Use [withCell] to derive a new board with a single cell changed.
class SudokuBoard {
  static const int size = 9;
  static const int boxSize = 3;

  final List<List<int>> _cells;

  SudokuBoard._(this._cells);

  /// Creates a board from a 9x9 matrix of integers (0..9).
  /// Throws [ArgumentError] if shape or values are invalid.
  factory SudokuBoard(List<List<int>> rows) {
    if (rows.length != size) {
      throw ArgumentError('Sudoku must have $size rows, got ${rows.length}.');
    }
    final copy = List<List<int>>.generate(size, (r) {
      final row = rows[r];
      if (row.length != size) {
        throw ArgumentError(
            'Row $r must have $size cells, got ${row.length}.');
      }
      return List<int>.generate(size, (c) {
        final v = row[c];
        if (v < 0 || v > 9) {
          throw ArgumentError('Cell ($r,$c) must be in 0..9, got $v.');
        }
        return v;
      }, growable: false);
    }, growable: false);
    return SudokuBoard._(copy);
  }

  /// All-zero board.
  factory SudokuBoard.empty() => SudokuBoard._(List<List<int>>.generate(
      size, (_) => List<int>.filled(size, 0, growable: false),
      growable: false));

  int cellAt(int row, int col) {
    _checkCoord(row, col);
    return _cells[row][col];
  }

  /// Returns the (row,col) coordinates of every empty cell.
  List<Point<int>> get emptyCells {
    final out = <Point<int>>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (_cells[r][c] == 0) out.add(Point(r, c));
      }
    }
    return out;
  }

  /// Returns a copy of the underlying matrix.
  List<List<int>> toRows() => List<List<int>>.generate(
      size, (r) => List<int>.from(_cells[r], growable: false),
      growable: false);

  /// Returns a new board with [value] placed at ([row], [col]).
  SudokuBoard withCell(int row, int col, int value) {
    _checkCoord(row, col);
    if (value < 0 || value > 9) {
      throw ArgumentError('Cell value must be in 0..9, got $value.');
    }
    final next = toRows();
    next[row][col] = value;
    return SudokuBoard._(next);
  }

  /// Whether all non-empty cells respect Sudoku rules.
  /// Empty cells (0) are ignored.
  bool get isValid {
    for (var i = 0; i < size; i++) {
      final rowSeen = <int>{};
      final colSeen = <int>{};
      for (var j = 0; j < size; j++) {
        final rv = _cells[i][j];
        final cv = _cells[j][i];
        if (rv != 0 && !rowSeen.add(rv)) return false;
        if (cv != 0 && !colSeen.add(cv)) return false;
      }
    }
    for (var br = 0; br < boxSize; br++) {
      for (var bc = 0; bc < boxSize; bc++) {
        final seen = <int>{};
        for (var r = br * boxSize; r < br * boxSize + boxSize; r++) {
          for (var c = bc * boxSize; c < bc * boxSize + boxSize; c++) {
            final v = _cells[r][c];
            if (v != 0 && !seen.add(v)) return false;
          }
        }
      }
    }
    return true;
  }

  /// Fully filled and valid.
  bool get isComplete {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (_cells[r][c] == 0) return false;
      }
    }
    return isValid;
  }

  int get filledCount {
    var n = 0;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (_cells[r][c] != 0) n++;
      }
    }
    return n;
  }

  void _checkCoord(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) {
      throw RangeError('Coordinate ($row,$col) is out of bounds.');
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SudokuBoard) return false;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (_cells[r][c] != other._cells[r][c]) return false;
      }
    }
    return true;
  }

  @override
  int get hashCode {
    var h = 0;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        h = 0x1fffffff & (h * 31 + _cells[r][c]);
      }
    }
    return h;
  }

  @override
  String toString() {
    final buf = StringBuffer();
    for (var r = 0; r < size; r++) {
      if (r > 0 && r % 3 == 0) buf.writeln('------+-------+------');
      for (var c = 0; c < size; c++) {
        if (c > 0 && c % 3 == 0) buf.write('| ');
        final v = _cells[r][c];
        buf.write(v == 0 ? '. ' : '$v ');
      }
      buf.writeln();
    }
    return buf.toString();
  }
}
