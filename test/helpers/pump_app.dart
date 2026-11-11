import 'package:flutter_bloc_boilerplate/l10n/localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Test utility extension that wraps widgets with the app's localization setup.
extension PumpApp on WidgetTester {
  /// Pumps [widget] as the home of a localized [MaterialApp].
  ///
  /// [locale] selects the active locale and defaults to English.
  /// [theme] overrides the app theme when a test depends on specific styling.
  /// [settle] waits for pending animations and microtasks after pumping.
  Future<void> pumpWidgetWithDependencies(
    Widget widget, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    bool settle = true,
  }) async {
    await pumpWidget(
      MaterialApp(
        locale: locale,
        theme: theme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: widget,
      ),
    );
    if (settle) {
      await pumpAndSettle();
    }
  }
}
