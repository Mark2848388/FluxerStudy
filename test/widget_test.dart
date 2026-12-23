import 'package:flutter_test/flutter_test.dart';
import 'package:fluxerstudy/app/fluxer_app.dart';

void main() {
  testWidgets('FluxerStudy opens its home screen', (tester) async {
    await tester.pumpWidget(const FluxerApp());
    expect(find.text('FluxerStudy'), findsOneWidget);
    expect(find.text('Предметы'), findsOneWidget);
  });
}
