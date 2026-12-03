import 'dart:ui';
import 'package:compass_landing/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('renderiza a landing sem overflow', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final w in [390.0, 900.0, 1440.0]) {
      tester.view.physicalSize = Size(w, 900);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const CompassLandingApp());
      await tester.pump();
      expect(find.text('Leve sua agência para uma nova direção.'), findsOneWidget);
    }
    addTearDown(tester.view.reset);
  });
}
