# Migrations SQLite

La base utilise `DatabaseSchema.currentVersion` et le callback `onUpgrade` de `openDatabase`.

Ajouter une nouvelle évolution sans supprimer les données :

1. Augmenter la version dans `database_schema.dart`.
2. Ajouter dans `runMigrations()` une branche pour le passage exact `oldVersion -> newVersion`.
3. Exécuter uniquement les commandes nécessaires à cette évolution.
4. Ne recréer aucune des sept tables existantes.
5. Ajouter un test avec une ancienne base de même schéma.

Ne pas placer le fichier binaire `ngeha.db` dans ce dossier.
