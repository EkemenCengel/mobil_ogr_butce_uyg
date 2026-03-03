import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_butce/main.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const OgrenciButceApp());
    expect(find.text('Öğrenci Bütçe'), findsOneWidget);
  });
}
