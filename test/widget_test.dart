import 'package:flutter_test/flutter_test.dart';
import 'package:cleanboost_demo/app.dart';

void main() {
  testWidgets('CleanBoost mở được màn chính', (tester) async {
    await tester.pumpWidget(const CleanBoostApp());
    expect(find.text('CleanBoost'), findsOneWidget);
    expect(find.text('TĂNG TỐC & DỌN RÁC'), findsOneWidget);
  });
}
