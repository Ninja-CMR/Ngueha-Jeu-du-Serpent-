# Snake Management

## Rôle

Le module `lib/snake_management` représente la structure, la longueur, la croissance, le mouvement et la présentation du serpent principal.

Il ne contient pas de logique de nourriture, de collision ou de score.

## Structure

- `models/` : modèle métier indépendant de Flutter.
- `growth/` : demandes de croissance différée et limites de longueur.
- `movement/` : contrat de déplacement, contrôleur et historique de positions.
- `animation/` : résolution des formes, catalogue des sprites et interpolation.
- `configuration/` : paramètres centralisés du serpent.
- `presentation/` : démonstration Flutter intégrée à la route `/snake-preview`.

## Modèle

`SnakeModel` contient les segments ordonnés. Le premier segment est la tête, les segments intermédiaires constituent le corps et le dernier est la queue.

`SnakeSegment` contient sa position, son ordre, son type, son orientation et sa forme graphique.

## Croissance

`SnakeGrowthController.requestGrowth(count)` place une demande différée. Elle est limitée par les longueurs minimale et maximale configurées.

`SnakeModel.grow(count, segmentSpacing)` ajoute les segments à l’arrière du serpent. Le testeur logique doit appeler cette opération lors du prochain tick applicable.

## Mouvement

`SnakeMovementController` applique le déplacement vers la direction actuelle et décale chaque segment vers la position du segment précédent.

Les changements vers la direction opposée sont refusés.

Le contrat reste dans `movement/snake_movement_contract.dart` pour permettre une intégration future avec le Movement System principal.

## Rendu

La résolution des sprites utilise quatre illustrations réelles :

- `assets/design/snake_head.png`
- `assets/design/snake_body_straight.png`
- `assets/design/snake_body_corner.png`
- `assets/design/snake_tail.png`

Les modèles ne connaissent pas les chemins des assets. Cette responsabilité appartient à `SnakeSpriteCatalog` dans la couche d’animation-présentation.

`SnakeInterpolator` sépare les mises à jour logiques des positions intermédiaires utilisées pendant le rendu.

## Démonstration

La page `/snake-preview` affiche le serpent dans le monde 2D. Les flèches changent sa direction et le bouton « Faire grandir » demande une croissance différée.

## Validation

```bash
flutter analyze
flutter test
```

Les tests couvrent la création du modèle, l’ordre des segments, la croissance, le mouvement, l’interpolation et la correspondance des sprites.
