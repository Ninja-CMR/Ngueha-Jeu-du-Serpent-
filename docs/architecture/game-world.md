# GameWorld de NGEHA

## Architecture

Les classes GameWorld indépendantes de Flutter décrivent les dimensions, définitions, instances, assets, terrain, caméra et couches. L’adaptation Flutter reste dans les widgets de rendu.

## Concepts

- `WorldObjectDefinition` : modèle générique réutilisable.
- `WorldObjectInstance` : occurrence placée avec position, taille, rotation et propriétés.
- `AssetRegistry` / `EnvironmentAssetCatalog` : résolution centralisée des ressources et fallback.
- `TerrainZone` / `TerrainLayer` : données des surfaces du monde.
- `WorldCamera` : conversion monde-écran et respect des limites.
- `WorldRenderLayer` : ordre de rendu stable.

## Maquette

La maquette complète sert de référence visuelle. Les PNG individuels ne sont pas présents dans `assets/`. Aucun placement précis ne peut donc être déclaré à partir d’assets absents sans fabrication. La première configuration centralisée conserve une dimension de référence de 1536 × 1024 et une zone de prévisualisation. Les coordonnées exactes doivent être ajoutées après découpage ou fourniture des assets individuels.

## Système de terrain

Le terrain est représenté par des zones rectangulaires réelles, extensibles vers des polygones ou tuiles. Cette approche convient mieux à une grande illustration cohérente qu’à un tileset automatique imposé.

## Rendu

Les modèles ne dépendent pas de Flutter. La couche d’adaptation peut convertir les positions monde en positions écran avec `WorldCamera`, puis dessiner les instances dans les couches prévues.

## Futures extensions

Collision, mouvement et nourriture pourront lire les limites, positions, comportement et propriétés des objets. Les placements procéduraux pourront être ajoutés après les placements manuels sans modifier les modèles.
