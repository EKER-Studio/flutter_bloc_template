import 'package:flutter_bloc_boilerplate/core/presentation/theme/app_feedback_theme.dart';
import 'package:flutter_bloc_boilerplate/core/presentation/utils/app_snackbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Color _expectedBackground(SnackBarType type, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return switch (type) {
    SnackBarType.success =>
      isDark
          ? AppFeedbackTheme.successBackgroundDark
          : AppFeedbackTheme.successBackgroundLight,
    SnackBarType.error =>
      isDark
          ? AppFeedbackTheme.errorBackgroundDark
          : AppFeedbackTheme.errorBackgroundLight,
    SnackBarType.warning =>
      isDark
          ? AppFeedbackTheme.warningBackgroundDark
          : AppFeedbackTheme.warningBackgroundLight,
    SnackBarType.info =>
      isDark
          ? AppFeedbackTheme.infoBackgroundDark
          : AppFeedbackTheme.infoBackgroundLight,
  };
}

IconData _defaultIcon(SnackBarType type) {
  return switch (type) {
    SnackBarType.success => Icons.check_circle_outline_rounded,
    SnackBarType.error => Icons.error_outline_rounded,
    SnackBarType.warning => Icons.warning_amber_rounded,
    SnackBarType.info => Icons.info_outline_rounded,
  };
}

void main() {
  for (final brightness in Brightness.values) {
    for (final type in SnackBarType.values) {
      testWidgets(
        'AppSnackBar renders ${type.name} styling in ${brightness.name} theme',
        (tester) async {
          SnackBarAction? action;
          if (type == SnackBarType.error) {
            action = SnackBarAction(label: 'Retry', onPressed: () {});
          }

          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(brightness: brightness),
              home: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => AppSnackBar.show(
                      context,
                      message: 'Message ${type.name}',
                      type: type,
                      action: action,
                    ),
                    child: const Text('Show'),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Show'));
          await tester.pump();

          expect(find.text('Message ${type.name}'), findsOneWidget);
          expect(find.byIcon(_defaultIcon(type)), findsOneWidget);

          final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
          expect(
            snackBar.backgroundColor,
            _expectedBackground(type, brightness),
          );
          expect(snackBar.behavior, SnackBarBehavior.floating);
          expect(snackBar.duration, const Duration(milliseconds: 3000));
          if (action != null) {
            expect(find.text('Retry'), findsOneWidget);
          }
        },
      );
    }
  }

  testWidgets('AppSnackBar honors a custom icon and duration', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AppSnackBar.show(
                context,
                message: 'Custom',
                icon: Icons.star,
                duration: const Duration(seconds: 5),
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump();

    expect(find.byIcon(Icons.star), findsOneWidget);
    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.duration, const Duration(seconds: 5));
  });

  testWidgets('AppSnackBar is a no-op without a ScaffoldMessenger', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: ThemeData(),
          child: Builder(
            builder: (context) {
              AppSnackBar.show(context, message: 'Ignored');
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(find.byType(SnackBar), findsNothing);
  });
}
