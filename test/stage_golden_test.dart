import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suii/kit.dart';
import 'package:suii/widgets/stage.dart';

/// The celebration is the product, so its key frames are pinned as
/// goldens: if the jump, the turn or the shockwave shifts, this fails.
///
/// Refresh with: flutter test --update-goldens
void main() {
  setUpAll(() async {
    // Without this the display face falls back to the test placeholder
    // and the SUII! frame tells you nothing.
    final bytes = File('assets/fonts/Anton-Regular.ttf').readAsBytesSync();
    await (FontLoader('Anton')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  setUp(() {
    // A phone-shaped surface, so the goldens frame the pitch and nothing else.
    final view = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
    view.physicalSize = const Size(390, 620);
    view.devicePixelRatio = 1.0;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);
  });

  // The test binding reports accessibility animations as disabled, which
  // is exactly the branch these goldens must not take. The override has
  // to sit inside MaterialApp, or its own MediaQuery wins.
  Widget harness(GlobalKey<StageState> key, int combo) => MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: false),
          child: child!,
        ),
        home: Scaffold(
          backgroundColor: const Color(0xFF07090D),
          body: RepaintBoundary(
            child: Stage(
              key: key,
              kit: kits.first,
              combo: combo,
              onCelebrate: () {},
              showHint: false,
            ),
          ),
        ),
      );

  testWidgets('the celebrant stands on the turf at rest', (tester) async {
    await tester.pumpWidget(harness(GlobalKey<StageState>(), 0));
    await expectLater(find.byType(Stage), matchesGoldenFile('goldens/stage_rest.png'));
  });

  testWidgets('the apex lifts and turns the celebrant', (tester) async {
    final key = GlobalKey<StageState>();
    await tester.pumpWidget(harness(key, 1));
    key.currentState!.trigger();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(Stage), matchesGoldenFile('goldens/stage_apex.png'));
    await tester.pumpAndSettle();
  });

  testWidgets('the landing fires the shockwave and the sparks', (tester) async {
    final key = GlobalKey<StageState>();
    await tester.pumpWidget(harness(key, 3));
    key.currentState!.trigger();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await expectLater(find.byType(Stage), matchesGoldenFile('goldens/stage_landing.png'));
    await tester.pumpAndSettle();
  });
}
