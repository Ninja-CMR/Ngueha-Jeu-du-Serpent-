enum WorldRenderLayer {
  terrain,
  environmentBack,
  actors,
  environmentFront,
  effects,
  interface,
}

class LayeredWorldItem<T> {
  const LayeredWorldItem({required this.layer, required this.item});

  final WorldRenderLayer layer;
  final T item;
}
