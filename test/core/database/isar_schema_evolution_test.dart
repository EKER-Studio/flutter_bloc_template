import 'package:flutter_bloc_boilerplate/features/settings/data/models/user_preferences_model.dart';
import 'package:flutter_bloc_boilerplate/features/todos/data/models/todo_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

/// Schema-evolution guard for the local Isar database.
///
/// Isar derives a collection id from the hash of its name and each property id
/// from its field index/name. Renaming either one makes existing rows
/// unreachable, while adding nullable/defaulted properties is safe.
void main() {
  group('Isar schema identity', () {
    test('collection and property ids match the frozen snapshot', () {
      final schemas = <CollectionSchema<dynamic>>[
        TodoModelSchema,
        UserPreferencesModelSchema,
      ];
      final byName = {for (final schema in schemas) schema.name: schema};

      expect(byName.keys.toSet(), _frozenSchema.keys.toSet());

      for (final entry in _frozenSchema.entries) {
        final schema = byName[entry.key]!;
        expect(
          schema.id,
          entry.value.id,
          reason:
              'Collection "${entry.key}" was renamed. Renaming a collection '
              'hides every existing row; add a new collection and migrate.',
        );

        for (final property in entry.value.properties.entries) {
          final actual = schema.properties[property.key];
          expect(
            actual,
            isNotNull,
            reason:
                'Property "${property.key}" was renamed or removed from '
                '"${entry.key}". Ship an explicit migration before editing.',
          );
          expect(
            actual!.id,
            property.value.id,
            reason:
                'Property id for "${property.key}" in "${entry.key}" changed.',
          );
          expect(
            actual.type,
            property.value.type,
            reason:
                'Property "${property.key}" in "${entry.key}" changed type.',
          );
        }
      }
    });
  });
}

class _FrozenCollection {
  const _FrozenCollection({required this.id, required this.properties});

  final int id;
  final Map<String, ({int id, IsarType type})> properties;
}

const Map<String, _FrozenCollection> _frozenSchema = {
  'TodoModel': _FrozenCollection(
    id: 4924789365587537652,
    properties: {
      'createdAt': (id: 0, type: IsarType.dateTime),
      'isCompleted': (id: 1, type: IsarType.bool),
      'title': (id: 2, type: IsarType.string),
    },
  ),
  'UserPreferencesModel': _FrozenCollection(
    id: 3603656307210587948,
    properties: {
      'isNotificationsEnabled': (id: 0, type: IsarType.bool),
      'themeMode': (id: 1, type: IsarType.string),
    },
  ),
};
