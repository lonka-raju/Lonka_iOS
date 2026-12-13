import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/core/speech/speech_service.dart';
import 'package:kids_learning/core/ui.dart';
import 'package:kids_learning/features/progress/progress_state.dart';
import 'package:kids_learning/features/settings/settings_state.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('home shows category cards and the language chooser', (tester) async {
    await pumpApp(tester);
    expect(find.text('Hello, friend!'), findsOneWidget);
    expect(find.text('English ABC'), findsOneWidget);
    expect(find.text('Numbers'), findsOneWidget);
    expect(find.text('Colors'), findsOneWidget);
    expect(find.text('Games'), findsOneWidget);
    expect(find.byKey(const ValueKey('language-chooser')), findsOneWidget);
  });

  testWidgets('choosing Telugu localizes the home labels', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.text('తెలుగు').first);
    await tester.pumpAndSettle();
    expect(find.text('సంఖ్యలు'), findsOneWidget);
    expect(find.text('రంగులు'), findsOneWidget);
    expect(h.container.read(settingsProvider).lang.code, 'te');
  });

  testWidgets('tapping capital and small letters speaks each phrase', (tester) async {
    final h = await pumpApp(tester);
    await tapText(tester, 'English ABC');
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Capital A'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.bySemanticsLabel('Small a'));
    await tester.pump(const Duration(milliseconds: 100));

    final lines = h.speech.spoken;
    expect(lines.length, 2);
    expect(lines[0].text, 'It is a capital A. A for Apple.');
    expect(lines[1].text, 'It is a small a. A for Apple.');
    expect(lines[0].locale, 'en-US');
    expect(lines[0].rate, SettingsState.defaultSpeed);
    expect(h.container.read(progressProvider).stars, 2);
  });

  testWidgets('number tiles speak "It is twenty five"', (tester) async {
    final h = await pumpApp(tester);
    await tapText(tester, 'Numbers');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('number-1')));
    await tester.pump(const Duration(milliseconds: 100));
    final tile = find.byKey(const ValueKey('number-25'));
    await tester.scrollUntilVisible(tile, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(tile);
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken.map((s) => s.text), ['It is one', 'It is twenty five']);
  });

  testWidgets('fruit tile speaks "This is an apple. Apple" in en-US', (tester) async {
    final h = await pumpApp(tester);
    await tapText(tester, 'Fruits');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('thing-apple')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken.single.text, 'This is an apple. Apple');
    expect(h.speech.spoken.single.locale, 'en-US');
  });

  testWidgets('Hindi UI speaks numbers in hi-IN', (tester) async {
    final h = await pumpApp(tester, prefs: {'settings.lang': 'hi'});
    await tapText(tester, 'गिनती');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('number-2')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken.single.text, 'यह दो है');
    expect(h.speech.spoken.single.locale, 'hi-IN');
  });

  testWidgets('voice off keeps tiles silent but still rewards stars', (tester) async {
    final h = await pumpApp(tester, prefs: {'settings.voiceOn': false});
    await tapText(tester, 'Fruits');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('thing-apple')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken, isEmpty);
    expect(h.container.read(progressProvider).stars, 1);
  });

  testWidgets('missing voice shows a friendly hint instead of failing', (tester) async {
    await pumpApp(
      tester,
      prefs: {'settings.lang': 'te'},
      speech: FakeSpeechService(availabilityResult: VoiceAvailability.missing),
    );
    await tapText(tester, 'సంఖ్యలు');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('number-3')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('తెలుగు'), findsWidgets);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('settings are behind a parent gate and can change the theme', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Grown-ups only'), findsOneWidget);

    final question = tester
        .widget<Text>(find.textContaining('What is'))
        .data!;
    final nums = RegExp(r'(\d+) \+ (\d+)').firstMatch(question)!;
    final sum = int.parse(nums.group(1)!) + int.parse(nums.group(2)!);
    await tester.tap(find.widgetWithText(FilledButton, '$sum'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(h.container.read(settingsProvider).themeMode, ThemeMode.dark);
  });

  testWidgets('quiz: wrong answer is gentle, right answer earns a star', (tester) async {
    final h = await pumpApp(tester);
    await tapText(tester, 'Games');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('game-colors')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));

    final prompt = tester.widget<Text>(find.byKey(const ValueKey('quiz-prompt'))).data!;
    expect(prompt, startsWith('Find the color '));
    expect(h.speech.spoken.first.text, prompt);

    final options = find.byWidgetPredicate(
        (w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('option-'));
    expect(options, findsNWidgets(4));

    final target = prompt.replaceFirst('Find the color ', '').toLowerCase();
    final correctKey = ValueKey('option-${target == 'sky blue' ? 'sky' : target}');
    final wrong = options.evaluate().map((e) => e.widget.key!).firstWhere((k) => k != correctKey);
    await tester.tap(find.byKey(wrong));
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken.last.text, 'Try again!');
    expect(h.container.read(progressProvider).stars, 0);

    await tester.tap(find.byKey(correctKey));
    await tester.pump(const Duration(milliseconds: 100));
    expect(h.speech.spoken.last.text, 'Yes! Great job!');
    expect(h.container.read(progressProvider).stars, 1);
    await tester.pump(const Duration(seconds: 3));
  });
}
