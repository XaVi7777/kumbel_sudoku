import 'package:flutter_test/flutter_test.dart';
import 'package:kumbel_sudoku/fixtures/sample_puzzles.dart';
import 'package:kumbel_sudoku/models/sudoku_board.dart';

void main() {
  group('SudokuBoard construction', () {
    test('empty board has all zeros', () {
      final board = SudokuBoard.empty();
      for (var r = 0; r < SudokuBoard.size; r++) {
        for (var c = 0; c < SudokuBoard.size; c++) {
          expect(board.cellAt(r, c), 0);
        }
      }
    });

    test('throws on wrong number of rows', () {
      expect(
        () => SudokuBoard(List.generate(8, (_) => List.filled(9, 0))),
        throwsArgumentError,
      );
    });

    test('throws on wrong number of columns', () {
      final rows = List.generate(9, (_) => List.filled(9, 0));
      rows[3] = List.filled(8, 0);
      expect(() => SudokuBoard(rows), throwsArgumentError);
    });

    test('throws when a cell value is out of range', () {
      final rows = List.generate(9, (_) => List.filled(9, 0));
      rows[0][0] = 10;
      expect(() => SudokuBoard(rows), throwsArgumentError);
    });
  });

  group('SudokuBoard immutability', () {
    test('withCell returns a new instance', () {
      final a = SudokuBoard.empty();
      final b = a.withCell(0, 0, 5);
      expect(identical(a, b), isFalse);
      expect(a.cellAt(0, 0), 0);
      expect(b.cellAt(0, 0), 5);
    });

    test('withCell rejects invalid coordinates and values', () {
      final a = SudokuBoard.empty();
      expect(() => a.withCell(-1, 0, 1), throwsRangeError);
      expect(() => a.withCell(0, 9, 1), throwsRangeError);
      expect(() => a.withCell(0, 0, 10), throwsArgumentError);
    });
  });

  group('SudokuBoard validators', () {
    test('isValid rejects duplicate digit in a row', () {
      final rows = List.generate(9, (_) => List.filled(9, 0));
      rows[0][0] = 5;
      rows[0][1] = 5;
      expect(SudokuBoard(rows).isValid, isFalse);
    });

    test('isValid rejects duplicate digit in a column', () {
      final rows = List.generate(9, (_) => List.filled(9, 0));
      rows[0][3] = 7;
      rows[4][3] = 7;
      expect(SudokuBoard(rows).isValid, isFalse);
    });

    test('isValid rejects duplicate digit in a 3x3 box', () {
      final rows = List.generate(9, (_) => List.filled(9, 0));
      rows[0][0] = 2;
      rows[1][1] = 2;
      expect(SudokuBoard(rows).isValid, isFalse);
    });

    test('isValid accepts the easy puzzle (with zeros)', () {
      expect(SamplePuzzles.easyPuzzle.isValid, isTrue);
    });

    test('isComplete true for a solved board', () {
      expect(SamplePuzzles.easySolution.isComplete, isTrue);
      expect(SamplePuzzles.easySolution.isValid, isTrue);
    });

    test('isComplete false when zeros remain', () {
      expect(SamplePuzzles.easyPuzzle.isComplete, isFalse);
    });
  });

  group('SudokuBoard equality', () {
    test('equal cells → equal boards', () {
      final a = SamplePuzzles.easyPuzzle;
      final b = SudokuBoard(a.toRows());
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('different cells → not equal', () {
      final a = SamplePuzzles.easyPuzzle;
      final b = a.withCell(2, 2, 1);
      expect(a, isNot(equals(b)));
    });
  });

  test('filledCount matches non-zero cells', () {
    expect(SudokuBoard.empty().filledCount, 0);
    expect(SamplePuzzles.easySolution.filledCount, 81);
    expect(SamplePuzzles.easyPuzzle.filledCount, lessThan(81));
  });
}
