# Ngueha-Jeu-du-Serpent-
Jeu de serpent classique contextualisée camerounais , avec l'histoire de Ngueha qui est un serpent qui au fil du temps cherche l'amour de sa vie 

# NGEHA — Jeu Snake mobile

> NGEHA est un jeu mobile Flutter comprenant un mode classique et un mode histoire. Cette documentation décrit l'état réellement constaté dans le dépôt au 30 novembre 2026 ainsi que l'organisation technique prévue.

## 1. Présentation du projet

| Élément | Description |
|---|---|
| Nom | NGEHA |
| Vision | Snake mobile centré sur Ngueha Samathan, qui accomplit des missions pour retrouver son amoureux |
| Méthode | Agile-itératif |
| Équipe |
| Plateformes prévues | Android et iOS |
| Technologies prévues | Flutter, Dart, SQLite, Git |
| Authentification V1 | Absente ; profil local automatique |
| Serveur distant | Aucun dans la V1 |

### Objectifs

- proposer un jeu Snake jouable sur appareil mobile ;
- conserver localement les scores, parties et progressions ;
- distinguer les règles du mode classique et du mode histoire ;
- rendre les données narratives structurées par chapitres et missions ;
- permettre une intégration collaborative par modules.

### Modes de jeu

- **Mode classique** : partie Snake indépendante de toute mission.
- **Mode histoire** : missions organisées en chapitres, avec objectifs, déblocage et progression.

> Statut global : les dix illustrations des maquettes NGEHA sont intégrées comme ressources visuelles. Le mode histoire comporte maintenant six niveaux enchaînés, avec objectifs de 15, 38, 16, 20, 25 et 20 pommes, une limite de huit minutes par niveau et une progression sauvegardée dans SQLite. Une victoire débloque le niveau suivant ; terminer en moins de deux minutes accorde cinq pommes bonus. Le sixième niveau ajoute un boss mobile à éviter ; après 20 pommes, le joueur voit le chapitre final puis un dialogue entre Samantha, Ngeha et son âme sœur. Les builds mobiles et les tests automatisés restent à exécuter avec un SDK Flutter disponible.

## 2. Fonctionnalités et statuts

| Fonctionnalité | Statut | Justification |
|---|---|---|
| Schéma SQLite des sept tables prévu | **Implémenté dans `ngueha.db`** | Tables et contraintes visibles dans la base |
| Deux modes de référence | **Implémenté dans les données** | `CLASSIC` et `STORY` présents dans `modes_jeu` |
| Profil joueur local | **Implémenté** | Création/récupération du profil local au démarrage |
| Parties classiques locales | **Implémenté** | Parties en cours, terminées et abandonnées enregistrées dans SQLite |
| Progression classique | **Implémenté** | Meilleur score, nombre de parties et score cumulé enregistrés et affichés |
| Chapitres et missions | **Implémenté** | Un chapitre de six niveaux, objectifs progressifs et boss final sont initialisés dans SQLite |
| Progression des missions | **Implémenté** | Le premier niveau est ouvert, chaque victoire débloque le suivant et les records sont conservés par mission |
| Application Flutter | **Implémenté** | Application Flutter avec navigation et configuration Android/iOS |
| Moteur Snake classique | **Implémenté** | Déplacement, directions, nourriture, croissance, score, collisions, pause et fin |
| UI / écrans | **Maquettes intégrées** | Les dix écrans du PDF servent de références visuelles plein écran ; les zones d’action sont reliées à la navigation et les terrains de jeu sont rendus en direct |
| `AppInitializer` | **Implémenté** | Initialisation SQLite et chargement du profil local |
| Services et repositories | **Implémenté** | Le dépôt histoire enregistre les parties, l’état des missions, les déblocages et les meilleurs scores |
| Tests Flutter / SQLite | **Présents, non exécutés** | Des tests couvrent les objectifs, le bonus, le déblocage, les records et les obstacles mobiles ; Flutter n’est pas disponible dans l’environnement courant |
| Migrations versionnées | **À implémenter** | Schéma initial versionné ; migrations futures à ajouter au besoin |
| Workflow Git | **Présent** | Dépôt Git actif |

## 3. Stack technique

### Technologies réellement présentes ou confirmées

| Technologie | Rôle | État |
|---|---|---|
| SQLite | Persistance locale | Base `ngueha.db` présente |
| Git | Gestion collaborative du code | À initialiser ou à renseigner dans le dépôt réel |
| Flutter | Application mobile | Projet Flutter présent ; commande `flutter` non disponible dans l’environnement de validation |
| Dart | Langage de Flutter | Sources Dart présentes ; commande `dart` non disponible dans l’environnement de validation |

### Packages

Les dépendances sont déclarées dans `pubspec.yaml`. SQLite utilise `sqflite`; la navigation utilise `go_router`. Les tests de base de données s'appuient sur `sqflite_common_ffi`.

## 4. Architecture

### Architecture cible

```mermaid
flowchart TD
    UI[Présentation / écrans Flutter] --> SVC[Services]
    UI --> GM[ClassicMode / StoryMode]
    GM --> ENG[GameEngine]
    GM --> MM[MissionManager]
    SVC --> REP[Repositories]
    MM --> REP
    REP --> DB[(SQLite)]

    subgraph Application
        UI
        GM
        ENG
        MM
        SVC
        REP
    end
```

| Couche | Responsabilité |
|---|---|
| Présentation | Widgets, écrans, affichage, captures d'entrées utilisateur |
| Logique de jeu | Déplacement, direction, serpent, nourriture, croissance, score, collisions et états |
| Modes | Règles propres au classique et à l'histoire |
| Missions | Objectifs narratifs, réussite, échec, déblocage |
| Services | Orchestration des opérations métier |
| Repositories | Accès aux données SQL et conversion vers les modèles |
| Stockage | Initialisation SQLite, ouverture, exécution des migrations |
| Base de données | Persistance locale des utilisateurs, parties, progressions et missions |

### Règles de dépendances

- les widgets ne doivent pas contenir toute la logique métier ;
- les écrans ne doivent pas exécuter directement les requêtes SQL ;
- `GameEngine` ne doit pas dépendre de `PlayerService` ou de l'authentification ;
- `ClassicMode` et `StoryMode` utilisent le moteur commun ;
- `MissionManager` gère les objectifs narratifs ;
- les repositories restent responsables de l'accès aux données ;
- les services orchestrent les opérations métier et les services techniques.

## 5. Structure

### Structure actuellement accessible

```text
Ngueha/
├── ngueha.db
└── RAPPORT Journalier.odt
```

- `ngueha.db` : base SQLite contenant le schéma, les modes de jeu de référence et les tables prévues.
- `RAPPORT Journalier.odt` : rapport journalier ; son contenu ne remplace pas la documentation technique.

### Structure cible proposée

```text
NGEHA/
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── app_initializer.dart
│   │   └── storage_service.dart
│   ├── data/
│   │   ├── repositories/
│   │   └── database/
│   ├── models/
│   ├── services/
│   ├── game/
│   │   ├── engine/
│   │   ├── classic_mode/
│   │   └── story_mode/
│   └── presentation/
├── test/
├── integration_test/
├── android/
├── ios/
├── pubspec.yaml
└── README.md
```

Cette arborescence est une cible à valider. Elle ne doit pas être créée avant que l'équipe ait confirmé les conventions du projet Flutter. Les dossiers réellement nécessaires doivent être installés par la génération du projet Flutter.

## 6. Base de données

### Fichier

La base livrée est `ngueha.db`. Il s'agit d'une base SQLite locale préinitialisée. À l'intégration

### Profil joueur local

La V1 ne contient pas de compte utilisateur connecté :

- le profil est créé automatiquement au premier lancement ;
- il est identifié par `users.id_user` ;
- il sert à rattacher parties, progressions et missions ;
- il doit être récupéré aux lancements suivants ;
- il ne doit pas être recréé à chaque démarrage ;
- aucun identifiant, mot de passe ou inscription distant n'est prévu.

### Schéma réel

| Table | Rôle |
|---|---|
| `users` | Profil local : pseudonyme et date de création |
| `modes_jeu` | Modes disponibles : classique ou histoire |
| `parties` | Historique et état d'une partie |
| `progressions` | Statistiques agrégées par utilisateur et mode |
| `chapitres` | Organisation narrative du mode histoire |
| `missions` | Missions associées à un chapitre et objectifs attendus |
| `progressions_missions` | Déblocage, accomplissement et meilleur score par mission |

### Relations principales

```mermaid
erDiagram
    users ||--o{ parties : joue
    users ||--o{ progressions : possède
    users ||--o{ progressions_missions : progresse
    modes_jeu ||--o{ parties : catégorise
    modes_jeu ||--o{ progressions : catégorise
    chapitres ||--o{ missions : contient
    missions o|--o{ parties : peut_rattacher
    missions ||--o{ progressions_missions : suit
```

### Contraintes réelles

- `users.pseudo` est obligatoire et vaut `Joueur 1` par défaut.
- `modes_jeu.code_mode` est unique : `CLASSIC` ou `STORY` sont présents.
- chaque partie appartient à un utilisateur et à un mode.
- une partie peut être rattachée à une mission.
- le score, la nourriture collectée et la durée doivent être positifs ou nuls.
- les statuts de partie sont `EN_COURS`, `TERMINEE` ou `ABANDONNEE`.
- une progression utilise une combinaison unique `(id_user, id_mode)`.
- une mission appartient obligatoirement à un chapitre.
- une progression de mission utilise une combinaison unique `(id_user, id_mission)`.
- les statuts de mission sont `VERROUILLEE`, `DEBLOQUEE` ou `TERMINEE`.
- un mode classique ne peut pas être associé à une mission.
- un mode histoire doit être associé à une mission.
- ces deux dernières règles sont appliquées sur les mises à jour de `parties` par le trigger `trg_parties_mode_mission_update`.

### Données de référence présentes

```text
modes_jeu
1  CLASSIC  Mode classique
2  STORY    Mode histoire
```

Le chapitre `Le voyage de Ngeha` contient six missions : 15, 38, 16, 20, 25 puis 20 pommes. Chaque mission est limitée à 480 secondes. Une fin de niveau en moins de 120 secondes rapporte cinq pommes bonus, ajoutées au score ; elles ne remplacent pas les pommes nécessaires à l’objectif. Le niveau 6 comporte un boss mobile : il faut l’éviter et collecter 20 pommes pour le vaincre. Les victoires et records sont enregistrés dans `progressions_missions`; une victoire ouvre le niveau suivant. La fin de la campagne affiche le chapitre final et le dialogue entre Samantha, Ngeha et son âme sœur.

### Migrations

Le schéma initial est versionné dans le code (`DatabaseSchema.currentVersion`), mais aucune migration incrémentale après la version 1 n'est encore définie. Avant toute modification du schéma :

1. documenter l'évolution ;
2. obtenir l'accord de l'équipe ;
3. créer une migration réversible si possible ;
4. mettre à jour les repositories concernés ;
5. tester les données existantes, nouvelles contraintes et valeurs par défaut ;
6. expliquer le processus de mise à niveau aux membres de l'équipe.

Toute modification directe de `ngueha.db` doit être évitée dans une PR sans stratégie explicite de migration.

## 7. Prérequis

Les versions minimales ne sont pas encore renseignées. Elles doivent être validées par l'équipe avant la mise en place définitive du projet.

Prérequis à vérifier :

- Git ;
- Flutter SDK compatible avec le projet, une fois le projet ajouté ;
- Dart SDK fourni avec Flutter ;
- Android Studio ou Android SDK pour Android ;
- émulateur Android ou appareil physique avec débogage USB ;
- Xcode et les outils Apple uniquement pour iOS sur macOS ;
- VS Code recommandé selon l'environnement de l'équipe.

Liens officiels :

- Flutter : https://docs.flutter.dev/get-started/install
- Android Studio : https://developer.android.com/studio
- Xcode : https://developer.apple.com/xcode/
- Git : https://git-scm.com/downloads

## 8. Installation initiale

### Dépôt réel non renseigné

Le dépôt Git et son URL ne sont pas disponibles dans le dossier actuel. Remplacer la valeur ci-dessous uniquement par l'URL officielle de l'équipe :

```bash
git clone <URL_OFFICIELLE_DU_DEPOT>
cd <DOSSIER_DU_PROJET>
```

Ne pas considérer `<URL_OFFICIELLE_DU_DEPOT>` comme une adresse fonctionnelle.

### À partir d'un projet Flutter confirmé

```bash
git status
flutter doctor
flutter pub get
flutter devices
flutter run
```

Ces commandes deviennent utilisables après création ou récupération du projet Flutter réel. Elles ne sont pas actuellement vérifiables dans ce dossier.

## 9. Mise à jour avec Git Pull

Une fois le dépôt distant réellement accessible :

```bash
git status
```

- si des changements locaux non commités existent, les examiner ;
- créer une sauvegarde par un commit local ou mettre les modifications de côté avec `git stash` ;
- récupérer la branche de référence choisie par l'équipe.

Workflow proposé à valider :

```bash
git switch develop
git pull --ff-only origin develop
git switch <branche-de-travail>
git merge develop
```

Alternative avec

```bash
git rebase develop
```

Ne pas utiliser `git pull` sans options tant que le workflow n'est pas validé. Eviter `git reset --hard` ou la suppression de fichiers conflictuels sans accord.

Après mise à jour :

```bash
git status
flutter pub get
flutter analyze
flutter test
flutter run
```

Les commandes Flutter ne doivent être lancées qu'une fois le projet Flutter présent.

## 10. Configuration de l'environnement

Aucune variable d'environnement, secret, fichier de signature, certificat ou configuration Android/iOS n'est actuellement disponible dans le dépôt accessible.

À mettre en place uniquement après validation :

- contraintes SDK dans `pubspec.yaml` ;
- package SQLite ;
- emplacement et initialisation de `ngueha.db` ;
- configuration Android ;
- configuration iOS ;
- éventuelles configurations d'émulateurs.

Ne jamais inscrire de mot de passe, clé API ou secret dans le dépôt.

## 11. Lancement de l

Après confirmation qu'un projet Flutter existe :

```bash
flutter devices
flutter run -d <ID_DEVICE>
```

Pour l'appareil par défaut :

```bash
flutter run
```

Sur Android, démarrer l'émulateur depuis Android Studio ou activer le débogage USB. Sur iOS, lancer un simulateur depuis macOS avec Xcode.

## 12. Développement des tâches

### 1. Prendre connaissance de la tâche

- lire l'objectif et les critères d'acceptation ;
- identifier le module et ses dépendances ;
- vérifier les fichiers impactés ;
- demander une clarification avant toute modification ambiguë.

### 2. Vérifier l'environnement

```bash
git status
git switch develop
git pull --ff-only origin develop
flutter doctor
flutter pub get
```

### 3. Créer une branche

Format recommandé :

```text
feature/<ID-TACHE>-<nom-court>
fix/<ID-TACHE>-<nom-court>
docs/<ID-TACHE>-<nom-court>
test/<ID-TACHE>-<nom-court>
refactor/<ID-TACHE>-<nom-court>
```

Exemples :

```bash
git switch -c feature/NGEHA-12-player-service
git switch -c feature/NGEHA-18-game-engine-movement
git switch -c fix/NGEHA-21-collision-detection
git switch -c test/NGEHA-25-engine-tests
```

### 4. Développer

- limiter les changements à la tâche ;
- respecter l'architecture modulaire ;
- ajouter les tests prévus ;
- ne pas modifier un schéma sans coordination ;
- respecter les maquettes et composants existants ;
- signaler les blocages rapidement.

### 5. Tester

Commandes standard Flutter, utilisables une fois le projet présent :

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
dart analyze
flutter test
```

Selon les plateformes :

```bash
flutter test integration_test
flutter build apk --debug
flutter build ios --debug
```

L'exécution iOS nécessite macOS et Xcode.

### 6. Commit

Convention proposée :

```text
feat: ajouter le service du profil local
fix: empêcher le serpent de faire demi-tour directement
docs: documenter l'installation
test: ajouter les tests de collision
refactor: séparer moteur et interface
chore: mettre à jour la configuration
```

Exemple :

```bash
git add <fichiers>
git diff --stat
git diff
git commit -m "feat: add local player service"
```

Ne pas committer les dossiers de build, caches, fichiers locaux ou secrets.

### 7. Push

```bash
git push -u origin feature/NGEHA-12-player-service
```

### 8. Pull Request

La PR doit inclure :

- l'identifiant et le titre de la tâche ;
- le résumé des modifications ;
- les fichiers et modules concernés ;
- les tests exécutés ;
- les limitations ou décisions prises ;
- les captures d'écran pour toute modification UI significative.

### 9. Review

Le reviewer vérifie :

- les critères d'acceptation ;
- les conventions Dart/Flutter ;
- l'architecture ;
- les tests ;
- les migrations SQL ;
- les régressions potentielles ;
- les conflits et les impacts sur les autres modules.

### 10. Merge

Le workflow de merge doit être choisi par l'équipe. Proposition : deux validations pour les changements critiques de schéma ou d'architecture, puis merge squash ou merge commit selon l'historique souhaité. Après le merge : vérifier `develop`, supprimer la branche distante et locale si cette règle est adoptée.

## 13. Conventions de code

- Dart : classes en `PascalCase` ;
- fichiers : `snake_case.dart` ;
- variables, paramètres et fonctions : `camelCase` ;
- constantes : convention Dart cohérente dans tout le projet ;
- imports : Dart, packages externes, puis imports internes, séparés en blocs ;
- modèles : données simples et sérialisation clairement séparée ;
- erreurs : ne pas masquer les erreurs SQLite ou métier ;
- services : coordonner les opérations sans devenir des stores UI ;
- repositories : isoler les requêtes SQL ;
- tests : noms clairs décrivant le comportement vérifié.

L'équipe doit activer `dart format`, `flutter analyze` et les règles recommandées dans `analysis_options.yaml` une fois les fichiers Flutter créés.

## 14. Développement selon les modules

### Base de données

1. comprendre les entités et relations ;
2. vérifier les contraintes existantes ;
3. préparer une migration ;
4. modifier les modèles uniquement si nécessaire ;
5. tester création, contraintes, lecture, modification et suppression ;
6. mettre à jour les repositories ;
7. annoncer toute modification de schéma.

### Services

1. définir une responsabilité unique ;
2. identifier les repositories ;
3. définir paramètres, résultats et erreurs ;
4. implémenter ;
5. tester les cas nominaux et les erreurs ;
6. vérifier les dépendances appelantes.

### GameEngine

1. identifier la règle ;
2. isoler l'état et les transitions ;
3. développer indépendamment des écrans ;
4. tester mouvements, collisions, croissance, score et conditions de fin ;
5. documenter tout changement de contrat.

### UI

1. consulter les maquettes disponibles ;
2. identifier l'écran et ses composants ;
3. vérifier les données nécessaires ;
4. construire une interface mobile adaptative ;
5. connecter la logique sans accès SQL direct ;
6. tester les interactions ;
7. fournir des captures en PR.

### Mode histoire

1. identifier le chapitre et la mission ;
2. vérifier objectifs et données ;
3. préparer la configuration du moteur ;
4. tester réussite, échec, déblocage et progression ;
5. vérifier la persistance locale.

### Tests

1. lister les cas attendus ;
2. ajouter les cas limites ;
3. écrire les tests ;
4. exécuter les tests unitaires et d'intégration pertinents ;
5. documenter les régressions observées.

## 15. Processus d'intégration

Avant l'intégration :

- tâche terminée ;
- critères d'acceptation vérifiés ;
- tests exécutés ;
- code formaté ;
- branche poussée ;
- PR complète

Pendant la review :

- vérifier les modifications module par module ;
- vérifier les conflits ;
- demander les corrections nécessaires.

Après la review :

- corriger les commentaires ;
- relancer les validations ;
- obtenir l'approbation ;
- fusionner ;
- vérifier la branche d'intégration ;
- supprimer la branche de travail si prévu.

## 16. Gestion des conflits Git

1. `git status` identifie les fichiers en conflit.
2. Mettre à jour la branche de référence selon le workflow.
3. Ouvrir chaque fichier concerné.
4. Rechercher les marqueurs `<<<<<<<`, `=======`, `>>>>>>>`.
5. comparer les deux versions et conserver les modifications nécessaires des deux côtés lorsque possible.
6. supprimer les marqueurs après vérification manuelle.
7. relancer formatage, analyse et tests.
8. pour un merge : `git add <fichiers>` puis `git commit` ;
9. pour un rebase : `git add <fichiers>` puis `git rebase --continue` ;
10. pousser la branche avec `git push`, ou `git push --force-with-lease` uniquement après rebase explicite et accord de l'équipe.

Ne pas supprimer arbitrairement les modifications d'un autre membre.

## 17. Tests et qualité

### État actuel

- tests unitaires du moteur Snake, de la campagne et des repositories SQLite présents dans `test/` ;
- tests existants du profil, de l'initialisation et de l'environnement de jeu ;
- l'analyse de l'éditeur ne signale pas d'erreur, mais les commandes `flutter`/`dart` et le contrôleur de tests VS Code sont indisponibles dans l'environnement courant, donc les tests n'ont pas pu être exécutés ici ;
- seules les migrations initiales du schéma sont définies.

### Couverture et validation restante

- unitaires : engine, direction, collision, croissance, score, bonus et déblocage de mission ;
- repositories : lecture/écriture SQLite, progression et record par mission ;
- services : création/récupération du profil ;
- intégration : démarrage, persistance et mise à jour de progression (exécution à confirmer) ;
- UI : navigation, états du jeu et interactions essentielles ;
- base : contraintes, clés étrangères, trigger et migrations.

## 18. Troubleshooting

| Symptôme | Cause possible | Solution |
|---|---|---|
| `flutter` ou `dart` introuvable | SDK absent ou `PATH` mal configuré | Installer Flutter et vérifier `flutter doctor` |
| Android SDK absent | Android Studio ou SDK incomplet | Installer les composants SDK requis |
| Émulateur non détecté | Virtualisation désactivée, SDK absent ou émulateur arrêté | Vérifier Android Studio et `flutter devices` |
| iOS impossible sur Linux | iOS nécessite macOS, Xcode et simulateur | Utiliser Android ou une machine macOS |
| Dépendances absentes | `pub get` non exécuté | Exécuter `flutter pub get` |
| Projet introuvable | Fichier `pubspec.yaml` absent | Confirmer que le dépôt Flutter réel a été cloné |
| Modifications après Pull | Conflits ou dépendances nouvelles | Lire `git status`, résoudre les conflits, relancer `flutter pub get` |
| Base SQLite inaccessible | Package ou chemin incorrect | Vérifier l'initialisation du stockage et les plateformes prises en charge |
| Contrainte SQLite rejetée | Statut, clé étrangère ou mission incompatible | Vérifier les valeurs et les règles du trigger |
| Application ne démarre pas | Configuration plateforme ou dépendance non installée | Exécuter `flutter doctor -v` puis `flutter run -v` |
| Test échoue | Régression, donnée de test ou environnement | Examiner le message, relancer le test ciblé et vérifier les changements récents |

## 19. Gestion des tâches

Chaque tâche doit idéalement contenir :

```markdown
## NGEHA-XX — Nom de la tâche

### Objectif
...

### Description
...

### Module concerné
...

### Dépendances
...

### Critères d'acceptation
- [ ] ...

### Tests attendus
- [ ] ...

### Responsable
...

### Priorité
...

### Statut
TODO
```

Une tâche doit être assez précise pour permettre au responsable d'identifier les fichiers, le besoin, les tests et la définition de terminé.

## 20. Direction artistique

La direction artistique et les dix écrans de référence sont fournis dans `assets/images/maquettes/`.

- toute nouvelle page doit respecter cette DA ;
- les composants doivent être cohérents avec ceux déjà réalisés ;
- les écrans doivent être adaptés au mobile ;
- les grandes modifications visuelles doivent être présentées en review ;
- les pages d’accueil, choix du mode, prologue, carte, détail de mission, jeu, pause, fin de niveau, chapitre final et épilogue utilisent les illustrations fournies comme références ;
- les nouveaux éléments et les terrains de jeu doivent conserver les couleurs, ornements et proportions mobiles de ces références.

## 21. Documentation future

Une documentation supplémentaire sera utile après création du projet Flutter :

```text
docs/
├── architecture/
│   ├── architecture.md
│   └── modules.md
├── database/
│   ├── schema.md
│   └── migrations.md
├── workflow/
│   ├── git-workflow.md
│   └── task-process.md
├── design/
│   └── design-system.md
└── testing/
    └── test-strategy.md
```

## 22. Informations à valider par l'équipe

- URL officielle du dépôt GitHub/GitLab ;
- branche d'intégration réelle : `develop`, `main` ou autre ;
- politique de merge : merge commit, squash ou rebase ;
- nombre minimum de reviews ;
- outil de suivi des tâches et convention des identifiants ;
- versions minimales Flutter, Dart et Android ;
- prise en charge iOS ;
- package SQLite retenu ;
- emplacement et mécanisme d'installation de `ngueha.db` ;
- stratégie de migration SQLite ;
- emplacement des maquettes et ressources graphiques ;
- arborescence Flutter finale ;
- noms des modules, fichiers et modèles à utiliser ;
- règles de déblocage des missions ;
- données initiales des chapitres et missions ;
- valeurs exactes des objectifs et seuils des bosses ;
- politique de mise à jour du pseudonyme utilisateur ;
- plateforme de CI/CD, si elle est prévue.

## 23. Recommandations prioritaires

1. Initialiser ou fournir le dépôt Git réel et documenter son remote.
2. Ajouter le projet Flutter et sa plateforme Android/iOS réellement choisie.
3. Ajouter un `pubspec.yaml`, `analysis_options.yaml` et un dossier `test/`.
4. Séparer la base SQL du binaire `ngueha.db` livré en ajoutant un schéma/migration versionné.
5. Implémenter `StorageService`, puis `PlayerService`, `PlayerRepository` et la récupération unique du profil.
6. Définir les modèles Dart correspondant aux tables et prévoir leurs tests.
7. Implémenter `GameEngine` indépendamment de la persistance et tester ses règles.
8. Mettre en place les modes classique et histoire avec le moteur commun.
9. Définir les règles de déblocage des missions et les données narratives.
10. Valider officiellement les conventions Git, branches et Pull Requests.
11. Centraliser les maquettes et le guide de direction artistique dans le dépôt.
12. Ajouter une stratégie CI minimale : formatage, analyse, tests et compilation Android.
