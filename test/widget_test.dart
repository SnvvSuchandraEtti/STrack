import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:s_track/main.dart';
import 'package:s_track/src/state/strack_store.dart';

void main() {
  testWidgets('STrack renders dual-portal shell', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => STrackStore(),
        child: const STrackApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('STrack'), findsWidgets);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
