import 'package:flutter_test/flutter_test.dart';
import 'package:online_agent_app/app.dart';

void main() {
  testWidgets('OnlineAgent app starts', (tester) async {
    await tester.pumpWidget(const OnlineAgentApp());

    expect(find.text('OnlineAgent'), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
  });
}