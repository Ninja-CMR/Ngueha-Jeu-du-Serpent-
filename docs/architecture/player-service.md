# PlayerService de NGEHA

## Rôle

`PlayerService` gère uniquement le profil local du joueur. Il récupère ou crée le profil dans la table SQLite `users`, conserve le joueur actif en mémoire pour la session courante et expose les opérations nécessaires aux modules futurs.

Il ne lance pas AppInitializer, ne manipule pas directement SQLite et ne développe aucun gameplay.

## Architecture

- `lib/models/player.dart` : modèle indépendant de l’interface.
- `lib/data/repositories/player_repository.dart` : accès SQL à `users` et conversions SQLite → `Player`.
- `lib/services/player_service.dart` : règles métier du joueur local.
- `lib/app/app_dependencies.dart` : adaptation utilisée par `AppInitializer`.

## Séquence de démarrage

1. `AppInitializer` ouvre la base via `StorageService`.
2. Il appelle `loadLocalPlayer()` dans `AppDependencies`.
3. `ProductionAppDependencies` ouvre la base et construit `PlayerService` avec `PlayerRepository`.
4. `getOrCreateLocalPlayer()` recherche le premier joueur.
5. Si aucun joueur n’existe, il crée `Joueur 1` dans `users`.
6. Le `Player` stable est retourné à AppInitializer puis à l’application READY.

## Méthodes

- `getOrCreateLocalPlayer()` : récupération ou création idempotente du profil local.
- `getCurrentPlayer()` : récupération du joueur actif ou depuis SQLite, sans création silencieuse.
- `getPlayerById()` : récupération optionnelle d’un joueur par `id_user`.
- `updatePseudo()` : normalisation et validation avant persistance.

## Concurrentiel et persistance

Les appels simultanés à `getOrCreateLocalPlayer()` sont regroupés dans une Future commune. L’identifiant SQLite reste stable entre les redémarrages. La date de création n’est pas modifiée après la création initiale.

## Erreurs

Les erreurs repository ou SQLite sont remontées. `PlayerServiceStatus.error` expose l’état métier. Une chaîne vide ou composée d’espaces est rejetée par `updatePseudo()` avec `ArgumentError`.

## Modules futurs

`GameRepository`, `ProgressionService` et `ProgressionRepository` pourront recevoir l’identifiant stable `Player.id` pour rattacher parties, scores et progressions. Aucun système de compte distant ou de plusieurs utilisateurs locaux n’est ajouté dans cette V1.
