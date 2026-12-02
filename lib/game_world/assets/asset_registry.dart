import 'asset_definition.dart';

class AssetRegistry {
  const AssetRegistry({
    this.fallbackPath,
    this.definitions = const <AssetDefinition>[],
  });

  final String? fallbackPath;
  final List<AssetDefinition> definitions;

  AssetDefinition? findById(String id) {
    for (final definition in definitions) {
      if (definition.id == id) return definition;
    }
    return null;
  }

  String resolvePath(String id) {
    final definition = findById(id);
    return definition?.primaryPath ?? fallbackPath ?? '';
  }

  List<String> findMissingReferences(Set<String> availablePaths) {
    final missing = <String>[];
    for (final definition in definitions) {
      if (!availablePaths.contains(definition.primaryPath)) {
        missing.add(definition.primaryPath);
      }
    }
    return List<String>.unmodifiable(missing);
  }
}
