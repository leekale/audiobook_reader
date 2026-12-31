import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:audiobook_reader/main.dart';

void main() {
  testWidgets('应用启动显示导入提示', (WidgetTester tester) async {
    await tester.pumpWidget(const AudiobookApp());

    expect(find.text('点击右上角导入 txt 书籍开始听书'), findsOneWidget);
    expect(find.byIcon(Icons.folder_open), findsOneWidget);
  });
}
