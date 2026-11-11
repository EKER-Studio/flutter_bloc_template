import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_boilerplate/features/todos/domain/entities/todo.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/bloc/todo_bloc.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/bloc/todo_event.dart';
import 'package:flutter_bloc_boilerplate/features/todos/presentation/screens/todo_screen_detail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_todo_repository.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows todo details and toggles completion state', (
    tester,
  ) async {
    final repository = FakeTodoRepository(
      initialTodos: [
        Todo(
          id: 1,
          title: 'Write docs',
          isCompleted: false,
          createdAt: DateTime(2025, 1, 2, 9, 30),
        ),
      ],
    );
    addTearDown(repository.dispose);
    final bloc = TodoBloc.fromRepository(repository)..add(const WatchTodos());
    addTearDown(bloc.close);

    await tester.pumpWidgetWithDependencies(
      BlocProvider<TodoBloc>.value(
        value: bloc,
        child: const TodoDetailScreen(todoId: 1),
      ),
    );

    expect(find.text('Write docs'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Created'), findsOneWidget);
    expect(find.text('2025-01-02 09:30'), findsOneWidget);

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets('shows not-found message when the todo does not exist', (
    tester,
  ) async {
    final repository = FakeTodoRepository();
    addTearDown(repository.dispose);
    final bloc = TodoBloc.fromRepository(repository)..add(const WatchTodos());
    addTearDown(bloc.close);

    await tester.pumpWidgetWithDependencies(
      BlocProvider<TodoBloc>.value(
        value: bloc,
        child: const TodoDetailScreen(todoId: 404),
      ),
    );

    expect(find.text('Task Details'), findsOneWidget);
    expect(find.text('Todo not found'), findsOneWidget);
  });

  testWidgets('deleting the todo closes the detail screen with a notice', (
    tester,
  ) async {
    final repository = FakeTodoRepository(
      initialTodos: [
        Todo(
          id: 1,
          title: 'Delete me',
          isCompleted: false,
          createdAt: DateTime(2025, 1, 2, 9, 30),
        ),
      ],
    );
    addTearDown(repository.dispose);
    final bloc = TodoBloc.fromRepository(repository)..add(const WatchTodos());
    addTearDown(bloc.close);

    await tester.pumpWidgetWithDependencies(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider<TodoBloc>.value(
                    value: bloc,
                    child: const TodoDetailScreen(todoId: 1),
                  ),
                ),
              ),
              child: const Text('Open details'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open details'));
    await tester.pumpAndSettle();

    expect(find.text('Delete me'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Todo was deleted'), findsOneWidget);
    expect(find.text('Open details'), findsOneWidget);
  });
}
