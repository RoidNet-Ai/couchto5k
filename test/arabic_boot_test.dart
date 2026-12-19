import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:couchto5k/app.dart';
import 'package:couchto5k/core/state/app_state.dart';

/// The app has to open in Arabic without throwing.
///
/// The delegate list used to name the material delegate and the English-only
/// widgets one, so the framework threw "this application's locale, ar, is not
/// supported by all of its localization delegates" on the Arabic boot. It still
/// rendered, which is why the capture harness produced every frame with the
/// exception logged and swallowed. A test that boots the app is the only check
/// that catches this: reading the delegate list does not.
void main() {
  testWidgets('boots in Arabic without throwing', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'ar',
      'flags': '{}',
      'steps': <String>[],
    });
    final state = AppState();
    await state.load();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AppRoot(state: state));
    await tester.pump(const Duration(milliseconds: 400));

    final error = tester.takeException();
    expect(error, isNull, reason: 'the Arabic boot threw: $error');
  });

  testWidgets('the Arabic locale is declared and resolves', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'ar',
      'flags': '{}',
      'steps': <String>[],
    });
    final state = AppState();
    await state.load();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(AppRoot(state: state));
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.supportedLocales.map((locale) => locale.languageCode),
        contains('ar'));
    expect(app.locale?.languageCode, 'ar');
    final context = tester.element(find.byType(Scaffold));
    expect(Localizations.localeOf(context).languageCode, 'ar');
    // The material strings are the framework's, but they have to be Arabic:
    // if the locale had fallen back, this would answer in English.
    expect(MaterialLocalizations.of(context).okButtonLabel, 'حسنًا');
  });
}
