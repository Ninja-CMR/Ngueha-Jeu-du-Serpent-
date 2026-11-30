# Schéma SQLite de NGEHA

Le schéma reproductible est basé sur `docs/database/ngueha.db`, créé dans SQLiteStudio et conservé comme référence de conception.

## Tables

- `users` : profil joueur local.
- `modes_jeu` : modes `CLASSIC` et `STORY`.
- `parties` : parties jouées et leurs statistiques.
- `progressions` : progression cumulée par utilisateur et mode.
- `chapitres` : chapitres du mode histoire.
- `missions` : missions associées à un chapitre.
- `progressions_missions` : progression d’une mission par utilisateur.

## Relations principales

- `missions.id_chapitre` → `chapitres.id_chapitre`, suppression en cascade.
- `parties.id_user` → `users.id_user`, suppression en cascade.
- `parties.id_mode` → `modes_jeu.id_mode`, suppression restreinte.
- `parties.id_mission` → `missions.id_mission`, suppression restreinte.
- `progressions.id_user` → `users.id_user`, suppression en cascade.
- `progressions.id_mode` → `modes_jeu.id_mode`, suppression restreinte.
- `progressions_missions.id_user` → `users.id_user`, suppression en cascade.
- `progressions_missions.id_mission` → `missions.id_mission`, suppression en cascade.

## Contraintes importantes

- Les identifiants sont des clés primaires SQLite `INTEGER PRIMARY KEY AUTOINCREMENT`.
- `modes_jeu.code_mode` est unique.
- Chaque utilisateur possède au plus une progression par mode.
- Chaque utilisateur possède au plus une progression par mission.
- Les compteurs et scores sont non négatifs.
- Les statuts sont contrôlés par des contraintes `CHECK`.
- Le trigger `trg_parties_mode_mission_update` empêche une mission sur une partie classique et exige une mission sur une partie histoire lors d’une mise à jour.

Les index validés couvrent les utilisateurs, modes, missions et dates des parties ainsi que les recherches de progression.
