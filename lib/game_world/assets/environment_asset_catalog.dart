import 'asset_definition.dart';
import 'asset_registry.dart';

class EnvironmentAssetCatalog {
  EnvironmentAssetCatalog({AssetRegistry? registry})
    : registry = registry ?? const AssetRegistry();

  final AssetRegistry registry;
  final Map<String, bool> _available = <String, bool>{};

  void registerAvailability(String path, bool available) {
    _available[path] = available;
  }

  bool isAvailable(String path) => _available[path] ?? false;

  String resolveAsset(String assetId) {
    final definition = registry.findById(assetId);
    if (definition == null) return registry.fallbackPath ?? '';
    if (isAvailable(definition.primaryPath)) return definition.primaryPath;
    if (definition.hasFallback && isAvailable(definition.fallbackPath!)) {
      return definition.fallbackPath!;
    }
    return registry.fallbackPath ?? definition.primaryPath;
  }

  AssetDefinition? find(String assetId) => registry.findById(assetId);
}
