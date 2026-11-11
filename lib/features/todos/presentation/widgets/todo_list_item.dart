import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/todo.dart';
import '../shared/format.dart';

/// List item widget displaying a todo item.
class TodoListItem extends StatelessWidget {
  const TodoListItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  /// The todo item to display.
  final Todo todo;

  /// Callback to execute when the todo is toggled.
  final VoidCallback onToggle;

  /// Callback to execute when the todo is deleted.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Theme.of(context).colorScheme.error,
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onError,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: () => context.pushNamed(
          AppRoute.todoDetail.name,
          pathParameters: {'id': todo.id.toString()},
        ),
        leading: Semantics(
          label: todo.isCompleted
              ? l10n.markAsNotDone(todo.title)
              : l10n.markAsDone(todo.title),
          child: Checkbox(
            value: todo.isCompleted,
            onChanged: (_) => onToggle(),
          ),
        ),
        title: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: double.infinity),
          child: Text(
            todo.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
              color: todo.isCompleted
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
        ),
        subtitle: Text(
          formatTodoDate(todo.createdAt),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
