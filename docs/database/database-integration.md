# Intégration SQLite de NGEHA

## Rôle

SQLite fournit le stockage local de NGEHA : utilisateurs, modes, parties, progressions, chapitres et missions. La base active est indépendante du dépôt.

## Emplacement

L’application crée automatiquement `ngeha.db` dans le répertoire privé fourni par `path_provider` : `getApplicationDocumentsDirectory()` sur les plateformes prises en charge. Cette base ne doit pas être copiée depuis `lib/` ou `assets/`.

## Initialisation

`AppInitializer` ouvre `StorageService`, qui délègue à `AppDatabase`. `AppDatabase.database` utilise une initialisation unique et ouvre la base avec la version définie dans `DatabaseSchema.currentVersion`.

Au premier lancement :

1. Les clés étrangères sont activées avec `PRAGMA foreign_keys = ON`.
2. Les sept tables sont créées depuis `DatabaseSchema.statements`.
3. Les index et le trigger validés sont créés.
4. Les modes `CLASSIC` et `STORY` sont insérés avec `INSERT OR IGNORE`.

## Schéma de référence

`docs/database/ngueha.db` est la base SQLiteStudio validée utilisée pour vérifier les tables, colonnes, clés, contraintes, index et relations. Elle reste une source de conception et ne doit pas être utilisée comme base active.

Le schéma reproductible est centralisé dans `lib/data/database/database_schema.dart`.

## Migrations

La version initiale est `1`. L’argument `onUpgrade` appelle `DatabaseSchema.runMigrations()`. Pour une migration future :

1. Augmenter `DatabaseSchema.currentVersion`.
2. Ajouter une méthode ou une branche de migration dans `runMigrations()`.
3. Passer de chaque ancienne version à la suivante avec des commandes `ALTER TABLE` ou autres commandes progressives.
4. Ne recréer ni supprimer toute la base.
5. Tester migration et données existantes.

## Tests

Exécuter :

```sh
flutter test test/database_setup_test.dart
```

Les tests utilisent une base temporaire FFI et un répertoire système temporaire. Ils ne modifient jamais la base locale réelle du joueur.

## Fichiers physiques

Les extensions `*.db`, `*.sqlite`, `*.sqlite3` et leurs fichiers journal sont ignorés par Git. Le binaire actif ne doit donc pas être commité.
