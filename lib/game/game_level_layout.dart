import 'game_engine.dart';

const GridPoint ngehaLogStart = GridPoint(12, 17);

const Set<GridPoint> ngehaLogCells = <GridPoint>{
  GridPoint(12, 17),
  GridPoint(13, 17),
  GridPoint(14, 17),
};

const Set<GridPoint> ngehaBerryBushes = <GridPoint>{
  GridPoint(2, 7),
  GridPoint(16, 10),
  GridPoint(18, 15),
};

const List<GridPoint> ngehaBoardObstacles = <GridPoint>[
  GridPoint(14, 5),
  GridPoint(2, 7),
  GridPoint(16, 10),
  GridPoint(3, 16),
  GridPoint(12, 17),
  GridPoint(13, 17),
  GridPoint(14, 17),
  GridPoint(18, 15),
];

const List<GridPoint> ngehaBossPatrol = <GridPoint>[
  GridPoint(11, 3),
  GridPoint(6, 3),
  GridPoint(6, 12),
  GridPoint(11, 12),
];

Set<GridPoint> ngehaBossCellsAt(GridPoint origin) => <GridPoint>{
  for (var y = 0; y < 3; y++)
    for (var x = 0; x < 3; x++) GridPoint(origin.x + x, origin.y + y),
};
