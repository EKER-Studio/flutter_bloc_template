import 'package:flutter/services.dart';
import 'package:flutter_bloc_boilerplate/core/presentation/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    test('lightTheme applies the light palette and component theming', () {
      final theme = AppTheme.lightTheme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme, AppTheme.lightColorScheme);
      expect(theme.scaffoldBackgroundColor, AppTheme.lightColorScheme.surface);
      expect(
        theme.textTheme.titleLarge?.fontSize,
        AppTheme.textTheme.titleLarge?.fontSize,
      );
      expect(
        theme.textTheme.titleLarge?.fontWeight,
        AppTheme.textTheme.titleLarge?.fontWeight,
      );
      expect(
        theme.appBarTheme.backgroundColor,
        AppTheme.lightColorScheme.surface,
      );
      expect(
        theme.appBarTheme.foregroundColor,
        AppTheme.lightColorScheme.onSurface,
      );
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.scrolledUnderElevation, 0);
      expect(theme.appBarTheme.surfaceTintColor, Colors.transparent);
      expect(theme.appBarTheme.systemOverlayStyle, SystemUiOverlayStyle.dark);
      expect(theme.cardTheme.elevation, 0);
      expect(
        theme.cardTheme.color,
        AppTheme.lightColorScheme.surfaceContainerLow,
      );
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.floatingActionButtonTheme.backgroundColor,
        AppTheme.lightColorScheme.primary,
      );
      expect(
        theme.snackBarTheme.backgroundColor,
        AppTheme.lightColorScheme.secondaryContainer,
      );
    });

    test('darkTheme applies the dark palette and component theming', () {
      final theme = AppTheme.darkTheme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme, AppTheme.darkColorScheme);
      expect(theme.scaffoldBackgroundColor, AppTheme.darkColorScheme.surface);
      expect(
        theme.textTheme.titleLarge?.fontSize,
        AppTheme.textTheme.titleLarge?.fontSize,
      );
      expect(
        theme.textTheme.titleLarge?.fontWeight,
        AppTheme.textTheme.titleLarge?.fontWeight,
      );
      expect(
        theme.appBarTheme.backgroundColor,
        AppTheme.darkColorScheme.surface,
      );
      expect(
        theme.appBarTheme.foregroundColor,
        AppTheme.darkColorScheme.onSurface,
      );
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.scrolledUnderElevation, 0);
      expect(theme.appBarTheme.surfaceTintColor, Colors.transparent);
      expect(theme.appBarTheme.systemOverlayStyle, SystemUiOverlayStyle.light);
      expect(theme.cardTheme.elevation, 0);
      expect(
        theme.cardTheme.color,
        AppTheme.darkColorScheme.surfaceContainerLow,
      );
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 48),
      );
      expect(
        theme.floatingActionButtonTheme.backgroundColor,
        AppTheme.darkColorScheme.primary,
      );
      expect(
        theme.snackBarTheme.backgroundColor,
        AppTheme.darkColorScheme.secondaryContainer,
      );
    });
  });
}
