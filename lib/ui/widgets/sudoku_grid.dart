import 'dart:math' show Point;

import 'package:flutter/material.dart';

import '../../models/sudoku_board.dart';

/// Renders a [SudokuBoard] as a 9x9 grid with bold 3x3 box separators.
/// Cells listed in [givenCells] are styled as immutable clues;
/// other filled cells (assumed solver-filled) are styled in the accent color.
class SudokuGrid extends StatelessWidget {
  const SudokuGrid({
    super.key,
    required this.board,
    required this.givenCells,
  });

  final SudokuBoard board;
  final Set<Point<int>> givenCells;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.outline, width: 2),
        ),
        child: Column(
          children: List.generate(SudokuBoard.size, (r) {
            return Expanded(
              child: Row(
                children: List.generate(SudokuBoard.size, (c) {
                  return Expanded(
                    child: _Cell(
                      value: board.cellAt(r, c),
                      isGiven: givenCells.contains(Point(r, c)),
                      row: r,
                      col: c,
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.value,
    required this.isGiven,
    required this.row,
    required this.col,
  });

  final int value;
  final bool isGiven;
  final int row;
  final int col;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final thin = BorderSide(color: colors.outlineVariant, width: 0.5);
    final thick = BorderSide(color: colors.outline, width: 2);
    final border = Border(
      top: row % 3 == 0 && row != 0 ? thick : thin,
      left: col % 3 == 0 && col != 0 ? thick : thin,
      right: BorderSide.none,
      bottom: BorderSide.none,
    );
    return Container(
      decoration: BoxDecoration(border: border, color: colors.surface),
      alignment: Alignment.center,
      child: Text(
        value == 0 ? '' : '$value',
        style: TextStyle(
          fontSize: 18,
          fontWeight: isGiven ? FontWeight.w700 : FontWeight.w500,
          color: isGiven ? colors.onSurface : colors.primary,
        ),
      ),
    );
  }
}
