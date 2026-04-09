import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lets_sing/core/lets_sing_app.dart';

void main() {
  testWidgets('bottom navigation tabs are shown', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LetsSingApp()));

    expect(find.text('歌いたいリスト'), findsAtLeastNWidgets(1));
    expect(find.text('歌ったリスト'), findsOneWidget);
    expect(find.text('設定'), findsOneWidget);
  });
}
