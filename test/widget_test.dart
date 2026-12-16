import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:daiying/app/app.dart';
import 'package:daiying/app/providers.dart';
import 'package:daiying/app/theme/app_colors.dart';
import 'package:daiying/app/theme/app_theme.dart';
import 'package:daiying/features/watchlist/data/app_database.dart';
import 'package:daiying/features/watchlist/data/drift_watchlist_repository.dart';

Widget _app(AppDatabase db) {
  return ProviderScope(
    overrides: [
      watchlistRepositoryProvider.overrideWithValue(
        DriftWatchlistRepository(db),
      ),
    ],
    child: const DaiyingApp(),
  );
}

/// 用有限次 pump 代替 pumpAndSettle，避免持续动画（加载圈、光标等）导致测试挂起。
Future<void> _pumpFrames(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _disposeApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 50));
  await db.close();
}

void main() {
  test('light 与 dark 使用不同的背景与文字色', () {
    expect(AppPalette.light.background, isNot(AppPalette.dark.background));
    expect(AppPalette.light.ink, isNot(AppPalette.dark.ink));
    expect(AppPalette.light.accent, isNot(AppPalette.dark.accent));
  });

  test('两套 ThemeData 的 brightness 正确', () {
    expect(AppTheme.light().brightness, Brightness.light);
    expect(AppTheme.dark().brightness, Brightness.dark);
  });

  testWidgets('空清单时首页显示待影与空状态', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(_app(db));
    await _pumpFrames(tester);

    expect(find.text('待影'), findsWidgets);
    expect(find.text('待看清单还是空的'), findsOneWidget);
    expect(find.text('添一场'), findsOneWidget);
    await _disposeApp(tester, db);
  });

  testWidgets('搜索 → 详情 → 加入待看 → 首页显示', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(db));
    await _pumpFrames(tester);

    await tester.tap(find.text('添一场'));
    await _pumpFrames(tester);
    expect(find.text('试试这些'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '星际');
    await tester.pump(const Duration(milliseconds: 350));
    await _pumpFrames(tester);
    expect(find.text('星际穿越'), findsOneWidget);

    await tester.tap(find.text('星际穿越'));
    await _pumpFrames(tester);
    expect(find.text('加入待看'), findsOneWidget);

    await tester.ensureVisible(find.text('加入待看'));
    await _pumpFrames(tester);
    await tester.tap(find.text('加入待看'));
    await _pumpFrames(tester);

    expect(find.text('星际穿越'), findsOneWidget);
    await _disposeApp(tester, db);
  });
}
