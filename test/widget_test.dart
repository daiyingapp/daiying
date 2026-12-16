import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daiying/app/app.dart';
import 'package:daiying/app/theme/app_colors.dart';
import 'package:daiying/app/theme/app_theme.dart';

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

  testWidgets('首页渲染待影与示例票根', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DaiyingApp()));
    await tester.pump();

    expect(find.text('待影'), findsWidgets);
    expect(find.text('星际穿越'), findsOneWidget);
    expect(find.text('添一场'), findsOneWidget);
  });

  testWidgets('点击添一场进入搜索占位页', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DaiyingApp()));
    await tester.pump();

    await tester.tap(find.text('添一场'));
    await tester.pumpAndSettle();

    expect(find.text('添加待看'), findsOneWidget);
    expect(find.text('搜索页骨架已就绪'), findsOneWidget);
  });
}
