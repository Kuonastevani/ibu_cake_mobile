import 'package:flutter_test/flutter_test.dart';
import 'package:ibu_cake_mobile/main.dart';

void main() {
  testWidgets('Rumah Ibu Cake app renders login screen', (tester) async {
    await tester.pumpWidget(const RumahIbuCakeApp());
    expect(find.text('Rumah Ibu Cake'), findsWidgets);
  });
}
