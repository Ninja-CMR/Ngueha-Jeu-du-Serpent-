class GameProgress {
  const GameProgress({
    required this.bestScore,
    required this.gamesPlayed,
    required this.totalScore,
  });

  final int bestScore;
  final int gamesPlayed;
  final int totalScore;

  factory GameProgress.fromMap(Map<String, Object?> map) => GameProgress(
    bestScore: map['meilleur_score']! as int,
    gamesPlayed: map['nombre_parties']! as int,
    totalScore: map['total_score']! as int,
  );
}
