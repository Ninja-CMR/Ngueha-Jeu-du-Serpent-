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

  Map<String, Object?> toMap() => <String, Object?>{
    'id_user': id,
    'pseudo': pseudo,
    'date_creation': createdAt,
  };

  Player copyWith({int? id, String? pseudo, String? createdAt}) {
    return Player(
      id: id ?? this.id,
      pseudo: pseudo ?? this.pseudo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Player &&
        id == other.id &&
        pseudo == other.pseudo &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode => Object.hash(id, pseudo, createdAt);
}
