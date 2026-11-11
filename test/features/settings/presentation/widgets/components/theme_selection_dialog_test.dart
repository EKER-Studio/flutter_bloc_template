import 'package:flutter_bloc_boilerplate/features/settings/domain/entities/user_preferences.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/widgets/components/theme_selection_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/pump_app.dart';

void main() {
  testWidgets('ThemeSelectionDialog lists theme modes and reports selection', (
    tester,
  ) async {
    UserThemeMode? selected;

    await tester.pumpWidgetWithDependencies(
      Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => ThemeSelectionDialog.show(
              context,
              currentMode: UserThemeMode.system,
              onSelected: (mode) => selected = mode,
            ),
            child: const Text('Open dialog'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('System default'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(selected, UserThemeMode.dark);
    expect(find.byType(ThemeSelectionDialog), findsNothing);
  });

  for (final (currentMode, targetMode, label) in [
    (UserThemeMode.light, UserThemeMode.dark, 'Dark'),
    (UserThemeMode.dark, UserThemeMode.light, 'Light'),
    (UserThemeMode.light, UserThemeMode.system, 'System default'),
  ]) {
    testWidgets('ThemeSelectionDialog selects $label', (tester) async {
      UserThemeMode? selected;

      await tester.pumpWidgetWithDependencies(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ThemeSelectionDialog.show(
                context,
                currentMode: currentMode,
                onSelected: (mode) => selected = mode,
              ),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(selected, targetMode);
      expect(find.byType(ThemeSelectionDialog), findsNothing);
    });
  }
}
