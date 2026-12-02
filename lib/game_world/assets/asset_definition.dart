class AssetDefinition {
  const AssetDefinition({
    required this.id,
    required this.category,
    required this.primaryPath,
    this.fallbackPath,
    this.referenceWidth,
    this.referenceHeight,
  });

  final String id;
  final String category;
  final String primaryPath;
  final String? fallbackPath;
  final double? referenceWidth;
  final double? referenceHeight;

  bool get hasFallback => fallbackPath != null && fallbackPath!.isNotEmpty;
}
