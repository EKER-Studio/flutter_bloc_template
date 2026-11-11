import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc_boilerplate/core/router/app_router.dart';
import 'package:flutter_bloc_boilerplate/core/router/app_routes.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/bloc/settings_event.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/screens/licenses_screen.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:flutter_bloc_boilerplate/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter_bloc_boilerplate/features/todos/domain/entities/todo.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/bloc/todo_event.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/screens/todo_screen.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/screens/todo_screen_detail.dart';
import 'package:flutter_bloc_boilerplate/l10n/localizations.dart';

import '../../helpers/fake_todo_repository.dart';
import '../../helpers/fake_user_preferences_repository.dart';

void main() {
  late FakeTodoRepository fakeTodoRepository;
  late FakeUserPreferencesRepository fakeUserPreferencesRepository;

  setUp(() {
    fakeTodoRepository = FakeTodoRepository(
      initialTodos: [
        Todo(
          id: 7,
          title: 'Router Todo',
          isCompleted: false,
          createdAt: DateTime(2025, 1, 2, 9, 30),
        ),
      ],
    );
    fakeUserPreferencesRepository = FakeUserPreferencesRepository();
    addTearDown(fakeTodoRepository.dispose);
    addTearDown(fakeUserPreferencesRepository.dispose);
  });

  Future<void> pumpTestApp(
    WidgetTester tester, {
    String? initialLocation,
  }) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    if (initialLocation != null) {
      router.go(initialLocation);
    }
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<TodoBloc>(
            create: (_) =>
                TodoBloc.fromRepository(fakeTodoRepository)
                  ..add(const WatchTodos()),
          ),
          BlocProvider<SettingsBloc>(
            create: (_) =>
                SettingsBloc.fromRepository(fakeUserPreferencesRepository)
                  ..add(const SettingsWatchStarted()),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  group('AppRouter Tests', () {
    test('AppRoute enum definitions have correct paths and names', () {
      expect(AppRoute.todos.path, '/');
      expect(AppRoute.todos.name, 'todos');
      expect(AppRoute.todoDetail.path, 'todos/:id');
      expect(AppRoute.todoDetail.name, 'todo_detail');
      expect(AppRoute.settings.path, '/settings');
      expect(AppRoute.settings.name, 'settings');
      expect(AppRoute.licenses.path, 'licenses');
      expect(AppRoute.licenses.name, 'licenses');
      expect(AppRoute.privacyPolicy.path, 'privacy-policy');
      expect(AppRoute.privacyPolicy.name, 'privacy_policy');
    });

    testWidgets('Renders TodoScreen on initial "/" route', (tester) async {
      await pumpTestApp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TodoScreen), findsOneWidget);
    });

    testWidgets('Navigates to SettingsScreen on "/settings" route', (
      tester,
    ) async {
      await pumpTestApp(tester, initialLocation: '/settings');
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('Navigates to LicensesScreen on "/settings/licenses" route', (
      tester,
    ) async {
      await pumpTestApp(tester, initialLocation: '/settings/licenses');
      await tester.pump();

      expect(find.byType(LicensesScreen), findsOneWidget);
    });

    testWidgets(
      'Navigates to PrivacyPolicyScreen on "/settings/privacy-policy" route',
      (tester) async {
        await pumpTestApp(tester, initialLocation: '/settings/privacy-policy');
        await tester.pumpAndSettle();

        expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      },
    );

    testWidgets('Navigates to TodoDetailScreen on "/todos/:id" route', (
      tester,
    ) async {
      await pumpTestApp(tester, initialLocation: '/todos/7');
      await tester.pumpAndSettle();

      expect(find.byType(TodoDetailScreen), findsOneWidget);
      expect(find.text('Router Todo'), findsOneWidget);
    });

    testWidgets('Renders error screen on unknown route', (tester) async {
      await pumpTestApp(tester, initialLocation: '/unknown-route-404');
      await tester.pumpAndSettle();

      expect(find.textContaining('Page not found'), findsOneWidget);
    });

    testWidgets('Navigates to SettingsScreen from TodoScreen action', (
      tester,
    ) async {
      await pumpTestApp(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });
}
