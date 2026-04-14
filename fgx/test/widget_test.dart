// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fgx/app.dart';

void main() {
  testWidgets('应用启动冒烟测试', (WidgetTester tester) async {
    // 构建应用，必须用 ProviderScope 包裹
    await tester.pumpWidget(
      const ProviderScope(
        child: MyApp(),
      ),
    );

    // 验证首页标题存在
    expect(find.text('Flutter Riverpod 学习路线'), findsOneWidget);
  });
}
