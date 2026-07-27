import 'package:flutter_test/flutter_test.dart';

import 'package:music_app/main.dart';

void main() {
  testWidgets('App boots to the Discover tab', (WidgetTester tester) async {
    await tester.pumpWidget(const MoodMusicApp());
    await tester.pump();

    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Favorites'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('By Mood'), findsOneWidget);
    expect(find.text('Happy'), findsOneWidget);
  });
}
