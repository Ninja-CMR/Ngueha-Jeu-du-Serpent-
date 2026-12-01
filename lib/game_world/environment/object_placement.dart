import '../models/world_object_instance.dart';

class ObjectPlacement {
  const ObjectPlacement({required this.instance, this.groupId});

  final WorldObjectInstance instance;
  final String? groupId;
}

class ObjectPlacementGroup {
  const ObjectPlacementGroup({required this.id, required this.placements});

  final String id;
  final List<ObjectPlacement> placements;
}
