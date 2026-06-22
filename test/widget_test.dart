import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hifazat/app.dart';

void main() {
  testWidgets('App renders without crashing (no location set)', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HifazatApp()),
    );
    expect(find.byType(HifazatApp), findsOneWidget);
  });
}
