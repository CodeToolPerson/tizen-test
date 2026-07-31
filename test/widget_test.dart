import 'package:flutter_test/flutter_test.dart';
import 'package:tizentest/main.dart';

void main() {
  testWidgets('首页可展示自定义播放入口', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('播放'), findsOneWidget);
    expect(find.textContaining('video_player_tizen'), findsOneWidget);
  });
}
