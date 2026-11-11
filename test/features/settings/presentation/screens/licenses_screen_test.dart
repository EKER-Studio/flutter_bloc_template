import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:flutter_bloc_boilerplate/features/settings/presentation/screens/licenses_screen.dart';
import 'package:flutter_bloc_boilerplate/l10n/localizations.dart';

void main() {
  testWidgets('LicensesScreen renders app bar and header info', (tester) async {
    final packageInfo = PackageInfo(
      appName: 'Flutter Boilerplate',
      packageName: 'com.example.flutter_bloc_boilerplate',
      version: '1.0.0',
      buildNumber: '1',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LicensesScreen(packageInfo: packageInfo),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Licenses'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
  });
}
