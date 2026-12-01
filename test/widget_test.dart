import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rzx_music/main.dart';

void main() {
  testWidgets('RZX Music opens the home screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: RzxMusicApp(),
      ),
    );

    expect(find.text('RZX MUSIC'), findsOneWidget);
    expect(find.text('YOUR MUSIC,\\nYOUR WORLD.'), findsOneWidget);
  });
}
