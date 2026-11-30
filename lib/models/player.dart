class Player {
  const Player({
    required this.id,
    required this.pseudo,
    required this.createdAt,
  });

  final int id;
  final String pseudo;
  final String createdAt;

  factory Player.fromMap(Map<String, Object?> map) {
    return Player(
      id: map['id_user']! as int,
      pseudo: map['pseudo']! as String,
      createdAt: map['date_creation']! as String,
    );
  }
}
