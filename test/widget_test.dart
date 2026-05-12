import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kumbel_sudoku/fixtures/sample_puzzles.dart';
import 'package:kumbel_sudoku/generator/sudoku_generator.dart';
import 'package:kumbel_sudoku/models/difficulty.dart';
import 'package:kumbel_sudoku/models/sudoku_board.dart';
import 'package:kumbel_sudoku/solver/sudoku_solver.dart';
import 'package:kumbel_sudoku/ui/sudoku_screen.dart';

/// Виджет-тесты используют фейковые реализации солвера и генератора,
/// поэтому UI проверяется независимо от того, готова ли реализация
/// `SudokuSolver`.
class _FakeGenerator implements SudokuGenerator {
  @override
  SudokuBoard generate(Difficulty difficulty) => SamplePuzzles.easyPuzzle;
}

class _FakeSolver implements SudokuSolver {
  @override
  SudokuBoard? solve(SudokuBoard puzzle) => SamplePuzzles.easySolution;
}

Widget _wrap() => MaterialApp(
      home: SudokuScreen(solver: _FakeSolver(), generator: _FakeGenerator()),
    );

Future<void> _pumpPhoneSized(WidgetTester tester, Widget app) async {
  await tester.binding.setSurfaceSize(const Size(412, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(app);
}

void main() {
  testWidgets('renders app shell with grid, selector, and both buttons',
      (tester) async {
    await _pumpPhoneSized(tester, _wrap());
    expect(find.text('Kumbel Sudoku'), findsOneWidget);
    expect(find.byKey(const ValueKey('generate-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('solve-button')), findsOneWidget);
    for (final d in Difficulty.values) {
      expect(find.text(d.label), findsOneWidget);
    }
  });

  testWidgets('tap Generate populates the board with clues', (tester) async {
    await _pumpPhoneSized(tester, _wrap());
    expect(find.text('5'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('generate-button')));
    await tester.pump();
    // easyPuzzle has a `5` at (0,0).
    expect(find.text('5'), findsWidgets);
  });

  testWidgets('tap Solve replaces the board with the solver result',
      (tester) async {
    await _pumpPhoneSized(tester, _wrap());
    await tester.tap(find.byKey(const ValueKey('generate-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('solve-button')));
    await tester.pump();
    // easySolution has 81 filled cells; ensure many digits show.
    expect(find.text('1'), findsWidgets);
    expect(find.text('9'), findsWidgets);
  });

  testWidgets('тап Solve до реализации solve() показывает снэкбар',
      (tester) async {
    await _pumpPhoneSized(
      tester,
      const MaterialApp(home: SudokuScreen()),
    );
    // Generator works out of the box, so the board has clues to solve.
    await tester.tap(find.byKey(const ValueKey('generate-button')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('solve-button')));
    await tester.pump();
    expect(
      find.textContaining('TODO: реализуйте SudokuSolver.solve'),
      findsOneWidget,
    );
  });
}
