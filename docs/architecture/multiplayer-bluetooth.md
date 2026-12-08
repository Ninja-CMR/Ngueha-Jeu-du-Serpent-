# Module multijoueur Bluetooth hors ligne — NGEHA

## Statut

**Prévu, non implémenté.**

Ce document décrit l'architecture du futur module multijoueur Bluetooth. Aucun composant, dépendance, écran, route ou configuration native ne doit être créé tant que les modes classique et histoire ne sont pas terminés.

## Objectif

Permettre à deux téléphones Android ou iOS de jouer hors ligne, sans Internet, sans réseau Wi-Fi partagé et sans serveur externe.

Une partie devra être lancée depuis le mode classique :

```text
Accueil
  -> Jouer
    -> Sélection des modes
      -> Mode classique
        -> Multijoueur Bluetooth
          -> Création ou recherche d'une partie
            -> Attente de l'adversaire
              -> Compte à rebours
                -> Partie
                  -> Résultat
```

Le mode multijoueur reste une option de la page de sélection des modes. Il ne doit pas remplacer le mode classique et ne doit pas être affiché comme un bouton principal sur la page d'accueil.

## Principes

- Fonctionnement totalement hors ligne.
- Bluetooth Low Energy comme technologie cible.
- Téléphone hôte autoritaire pour les règles et les collisions.
- Téléphone invité principalement responsable de ses commandes.
- Échange uniquement de données structurées, jamais d'images ou d'animation complète.
- Une déconnexion doit terminer ou suspendre la partie proprement.
- Le joueur doit toujours pouvoir revenir à l'écran précédent.

## Architecture cible

```text
features/multiplayer/
  presentation/
    bluetooth_lobby_page.dart
    bluetooth_waiting_page.dart
    bluetooth_result_page.dart
  bluetooth/
    bluetooth_transport.dart
    bluetooth_discovery.dart
    bluetooth_host.dart
    bluetooth_client.dart
    bluetooth_messages.dart

lib/game/
  classic_game.dart
  multiplayer_game.dart
```

Ces fichiers restent à créer uniquement lorsque le module est priorisé.

Le module devra dépendre de `ClassicGameController` ou d'une version spécialisée qui réutilise les règles communes du Snake, sans modifier le moteur monojoueur existant.

## Interfaces prévues

### Sélection des modes

La sélection des modes affiche trois cartes verticales :

1. Mode classique.
2. Mode histoire.
3. Mode multijoueur.

La carte multijoueur pourra indiquer « Bluetooth hors ligne ».

### Lobby Bluetooth

Deux actions principales :

- **Créer une partie** : ouvre un service Bluetooth et attend un joueur.
- **Rejoindre une partie** : recherche les parties disponibles et propose une liste.

Le lobby doit afficher :

- Nom ou pseudonyme du joueur local.
- État Bluetooth.
- Appareils ou parties détectés.
- Joueur connecté.
- Bouton de lancement réservé à l'hôte.
- Bouton retour.

### Écran d'attente

- Hôte et invité sont identifiés.
- L'état « connecté » est visible.
- La synchronisation initiale est confirmée.
- L'hôte lance la partie.
- Les deux appareils affichent le même compte à rebours : 3, 2, 1.

### Partie multijoueur

La partie conserve :

- Plateau classique commun.
- Deux serpents distinctement identifiés.
- Okok partagé comme nourriture.
- Score de chaque joueur.
- Boutons directionnels ou glissement.
- Bouton pause.
- Signal de déconnexion.

### Résultat

- Gagnant ou égalité.
- Score des deux joueurs.
- Nombre d'okok collectés.
- Rejouer.
- Retour au lobby.
- Retour au mode classique ou à l'accueil.

## Gestion du jeu

Seul le téléphone hôte doit calculer :

- Positions des serpents.
- Direction courante.
- Croissance.
- Apparition de l'Okok.
- Détection des murs.
- Collision avec les serpents.
- Scores.
- Fin de partie.
- Horloge du tour.

Les invités doivent envoyer leur direction à l'hôte. L'hôte transmet ensuite un état complet ou un paquet différentiel aux appareils connectés.

## Messages Bluetooth proposés

Format JSON minimal :

```json
{
  "type": "direction",
  "playerId": "player_2",
  "direction": "up",
  "sequence": 42
}
```

État partagé :

```json
{
  "type": "state",
  "tick": 42,
  "status": "running",
  "players": [
    { "id": "player_1", "snake": [[8, 13], [7, 13]], "score": 3 },
    { "id": "player_2", "snake": [[8, 20], [9, 20]], "score": 2 }
  ],
  "food": [12, 10]
}
```

## Synchronisation

- L'hôte avance toutes les 150 ms environ.
- Chaque direction porte un numéro de séquence.
- L'hôte ignore les directions arrivées trop tard.
- Une direction opposée doit être refusée côté jeu.
- Les écrans invités attendent l'état autoritaire de l'hôte.
- Un appareil déconnecté doit être identifié sans bloquer l'interface.

## Permissions Android

À prévoir dans `android/app/src/main/AndroidManifest.xml` :

- `BLUETOOTH_SCAN`.
- `BLUETOOTH_CONNECT`.
- `BLUETOOTH_ADVERTISE` si le périphérique publie un service.
- Permissions fines ou grossières seulement si exigées par certaines versions Android.

À prévoir dans le code Dart :

- Détection Bluetooth désactivé.
- Demande de permissions au moment utile.
- Gestion du refus permanent.
- Bouton permettant d'ouvrir les paramètres système.
- Retour explicite si le terminal ne prend pas Bluetooth en charge.

## Permissions iOS

À prévoir dans `ios/Runner/Info.plist` :

- Description d'utilisation Bluetooth via `NSBluetoothAlwaysUsageDescription`.
- Description optionnelle liée à la découverte locale si elle est utilisée.

Des restrictions Apple peuvent imposer des descriptions explicites et une prise en compte de l'état d'autorisation avant toute découverte.

## Dépendances futures

Aucune dépendance n'est nécessaire pour rédiger ou planifier ce module.

Lors de l'implémentation, choisir un package Bluetooth compatible Android/iOS. Une solution devra au minimum permettre :

- Scan des périphériques.
- Publication d'un service.
- Connexion client/serveur.
- Lecture et écriture sur une caractéristique.
- État de connexion.
- Détection de déconnexion.

La solution finale devra être validée sur les deux plateformes, pas seulement sur Android.

## Complexité estimée

- Lobby et découverte : moyenne.
- Connexion fiable et reprise : moyenne à élevée.
- Synchronisation de deux joueurs : élevée.
- Gestion des déconnexions : élevée.
- Compatibilité Android + iOS : élevée.

Estimation globale indicative : plusieurs semaines à quelques mois pour une première version réellement stabilisée.

## Phases conseillées

1. Terminer le mouvement solo, les contrôles tactiles, les collisions et l'Okok.
2. Stabiliser le mode classique sur appareils réels.
3. Créer une interface Bluetooth isolée.
4. Implémenter uniquement la connexion hôte/invité.
5. Ajouter la synchronisation des directions.
6. Ajouter le serpent adverse et les scores.
7. Ajouter collision, égalité, victoire et déconnexion.
8. Tester longuement sur Android puis sur iOS.

## Hors périmètre pour cette étape

- Aucun code Bluetooth.
- Aucun package Bluetooth.
- Aucune modification native Android ou iOS.
- Aucun écran d'attente ou lobby.
- Aucun changement de route.
- Aucune modification du `GameEngine`.
- Aucun mode histoire modifié.
- Aucun profil ou serveur distant.

## Point d'intégration futur

La route déjà existante pour le mode classique ne doit pas être remplacée.

Le module Bluetooth devra créer une nouvelle route dédiée uniquement après validation du gameplay classique. L'accueil doit conserver son bouton « Jouer », puis la sélection des modes pourra ensuite présenter classique, histoire et multijoueur.
