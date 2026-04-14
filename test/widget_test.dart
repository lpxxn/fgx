import 'package:flutter_test/flutter_test.dart';

import 'package:fgx/main.dart';

void main() {
  testWidgets('Home shows lesson title', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.textContaining('GetX 第 1 阶段'), findsOneWidget);
  });
}
