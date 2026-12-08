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

La maquette complète sert de référence visuelle, mais aucun fichier de maquette n’est actuellement présent dans le dépôt. Les assets individuels disponibles sont intégrés dans une configuration centrale de 1536 × 1024 : sol, rivière, rochers, buissons, hutte et arbres. Les placements actuels sont déterministes et réutilisent les assets individuels; ils doivent être recalibrés visuellement dès que la maquette complète ou ses coordonnées sont fournies.

## Système de terrain

Le terrain est représenté par des zones rectangulaires réelles, extensibles vers des polygones ou tuiles. Cette approche convient mieux à une grande illustration cohérente qu’à un tileset automatique imposé.

## Rendu

Les modèles ne dépendent pas de Flutter. La couche d’adaptation peut convertir les positions monde en positions écran avec `WorldCamera`, puis dessiner les instances dans les couches prévues.

## Futures extensions

Collision, mouvement et nourriture pourront lire les limites, positions, comportement et propriétés des objets. Les placements procéduraux pourront être ajoutés après les placements manuels sans modifier les modèles.
