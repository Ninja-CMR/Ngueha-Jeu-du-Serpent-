class StoryMissionDefinition {
  const StoryMissionDefinition({
    required this.level,
    required this.title,
    required this.description,
    required this.foodTarget,
    this.isBoss = false,
  });

  static const int timeLimitSeconds = 8 * 60;
  static const int bonusWindowSeconds = 2 * 60;
  static const int bonusApples = 5;

  static const List<StoryMissionDefinition> campaign =
      <StoryMissionDefinition>[
        StoryMissionDefinition(
          level: 1,
          title: 'Niveau 1',
          description: 'Récoltez 15 pommes.',
          foodTarget: 15,
        ),
        StoryMissionDefinition(
          level: 2,
          title: 'Niveau 2',
          description: 'Récoltez 38 pommes.',
          foodTarget: 38,
        ),
        StoryMissionDefinition(
          level: 3,
          title: 'Le chemin des rochers',
          description: 'Récoltez 16 pommes en évitant les obstacles.',
          foodTarget: 16,
        ),
        StoryMissionDefinition(
          level: 4,
          title: 'Niveau 4',
          description: 'Récoltez 20 pommes.',
          foodTarget: 20,
        ),
        StoryMissionDefinition(
          level: 5,
          title: 'Niveau 5',
          description: 'Récoltez 25 pommes.',
          foodTarget: 25,
        ),
        StoryMissionDefinition(
          level: 6,
          title: 'Le boss final',
          description: 'Évitez le boss et récoltez 20 pommes pour le vaincre.',
          foodTarget: 20,
          isBoss: true,
        ),
      ];

  final int level;
  final String title;
  final String description;
  final int foodTarget;
  final bool isBoss;

  int bonusForElapsedSeconds(int elapsedSeconds) =>
      elapsedSeconds < bonusWindowSeconds ? bonusApples : 0;

  static StoryMissionDefinition forLevel(int level) {
    for (final mission in campaign) {
      if (mission.level == level) return mission;
    }
    throw ArgumentError.value(level, 'level', 'Le niveau doit être compris entre 1 et 6.');
  }
}

class StoryMissionProgress {
  const StoryMissionProgress({
    required this.missionId,
    required this.definition,
    required this.status,
    required this.bestScore,
  });

  final int missionId;
  final StoryMissionDefinition definition;
  final String status;
  final int bestScore;

  bool get isUnlocked => status != 'VERROUILLEE';
  bool get isCompleted => status == 'TERMINEE';

  factory StoryMissionProgress.fromMap(Map<String, Object?> map) {
    final level = map['ordre_mission']! as int;
    return StoryMissionProgress(
      missionId: map['id_mission']! as int,
      definition: StoryMissionDefinition.forLevel(level),
      status: map['statut']! as String,
      bestScore: map['meilleur_score']! as int,
    );
  }
}
