enum Difficulty {
  easy,
  medium,
  hard;

  String get label => switch (this) {
        Difficulty.easy => 'Easy',
        Difficulty.medium => 'Medium',
        Difficulty.hard => 'Hard',
      };

  /// Target number of filled cells (clues) on a generated puzzle.
  /// A standard 9x9 Sudoku has 81 cells.
  int get targetClueCount => switch (this) {
        Difficulty.easy => 40,
        Difficulty.medium => 32,
        Difficulty.hard => 26,
      };

  /// Acceptable clue-count tolerance for generator tests.
  int get clueTolerance => 4;
}
