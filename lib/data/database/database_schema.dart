class DatabaseSchema {
  static const int currentVersion = 1;

  static const List<String> statements = <String>[
    '''
    CREATE TABLE IF NOT EXISTS users (
      id_user INTEGER PRIMARY KEY AUTOINCREMENT,
      pseudo TEXT NOT NULL DEFAULT 'Joueur 1',
      date_creation TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS modes_jeu (
      id_mode INTEGER PRIMARY KEY AUTOINCREMENT,
      code_mode TEXT NOT NULL UNIQUE,
      nom_mode TEXT NOT NULL,
      description TEXT
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS chapitres (
      id_chapitre INTEGER PRIMARY KEY AUTOINCREMENT,
      titre TEXT NOT NULL,
      description TEXT,
      ordre_chapitre INTEGER NOT NULL UNIQUE,
      seuil_puissance_boss INTEGER DEFAULT 0,
      CHECK (ordre_chapitre > 0),
      CHECK (seuil_puissance_boss >= 0)
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS missions (
      id_mission INTEGER PRIMARY KEY AUTOINCREMENT,
      id_chapitre INTEGER NOT NULL,
      titre TEXT NOT NULL,
      description TEXT,
      ordre_mission INTEGER NOT NULL,
      objectif_nourriture INTEGER NOT NULL DEFAULT 0,
      temps_reference_secondes INTEGER NOT NULL DEFAULT 0,
      configuration_json TEXT,
      FOREIGN KEY (id_chapitre) REFERENCES chapitres(id_chapitre) ON DELETE CASCADE,
      UNIQUE (id_chapitre, ordre_mission),
      CHECK (ordre_mission > 0),
      CHECK (objectif_nourriture >= 0),
      CHECK (temps_reference_secondes >= 0)
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS parties (
      id_partie INTEGER PRIMARY KEY AUTOINCREMENT,
      id_user INTEGER NOT NULL,
      id_mode INTEGER NOT NULL,
      id_mission INTEGER,
      score INTEGER NOT NULL DEFAULT 0,
      nourriture_collectee INTEGER NOT NULL DEFAULT 0,
      duree_secondes INTEGER NOT NULL DEFAULT 0,
      statut TEXT NOT NULL DEFAULT 'EN_COURS',
      date_debut TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      date_fin TEXT,
      FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
      FOREIGN KEY (id_mode) REFERENCES modes_jeu(id_mode) ON DELETE RESTRICT,
      FOREIGN KEY (id_mission) REFERENCES missions(id_mission) ON DELETE RESTRICT,
      CHECK (score >= 0),
      CHECK (nourriture_collectee >= 0),
      CHECK (duree_secondes >= 0),
      CHECK (statut IN ('EN_COURS', 'TERMINEE', 'ABANDONNEE'))
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS progressions (
      id_progression INTEGER PRIMARY KEY AUTOINCREMENT,
      id_user INTEGER NOT NULL,
      id_mode INTEGER NOT NULL,
      meilleur_score INTEGER NOT NULL DEFAULT 0,
      nombre_parties INTEGER NOT NULL DEFAULT 0,
      total_score INTEGER NOT NULL DEFAULT 0,
      date_derniere_partie TEXT,
      FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
      FOREIGN KEY (id_mode) REFERENCES modes_jeu(id_mode) ON DELETE RESTRICT,
      UNIQUE (id_user, id_mode),
      CHECK (meilleur_score >= 0),
      CHECK (nombre_parties >= 0),
      CHECK (total_score >= 0)
    )
    ''',
    '''
    CREATE TABLE IF NOT EXISTS progressions_missions (
      id_progression_mission INTEGER PRIMARY KEY AUTOINCREMENT,
      id_user INTEGER NOT NULL,
      id_mission INTEGER NOT NULL,
      statut TEXT NOT NULL DEFAULT 'VERROUILLEE',
      meilleur_score INTEGER NOT NULL DEFAULT 0,
      date_validation TEXT,
      FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
      FOREIGN KEY (id_mission) REFERENCES missions(id_mission) ON DELETE CASCADE,
      UNIQUE (id_user, id_mission),
      CHECK (meilleur_score >= 0),
      CHECK (statut IN ('VERROUILLEE', 'DEBLOQUEE', 'TERMINEE'))
    )
    ''',
  ];

  static const List<String> indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_parties_user ON parties(id_user)',
    'CREATE INDEX IF NOT EXISTS idx_parties_mode ON parties(id_mode)',
    'CREATE INDEX IF NOT EXISTS idx_parties_mission ON parties(id_mission)',
    'CREATE INDEX IF NOT EXISTS idx_parties_date ON parties(date_debut)',
    'CREATE INDEX IF NOT EXISTS idx_progressions_user ON progressions(id_user)',
    'CREATE INDEX IF NOT EXISTS idx_progressions_missions_user ON progressions_missions(id_user)',
    'CREATE INDEX IF NOT EXISTS idx_missions_chapitre ON missions(id_chapitre)',
  ];

  static const String partyModeTrigger = '''
    CREATE TRIGGER IF NOT EXISTS trg_parties_mode_mission_update
    BEFORE UPDATE OF id_mode, id_mission ON parties
    FOR EACH ROW
    BEGIN
      SELECT CASE
        WHEN (SELECT code_mode FROM modes_jeu WHERE id_mode = NEW.id_mode) = 'CLASSIC'
          AND NEW.id_mission IS NOT NULL
        THEN RAISE(ABORT, 'Une partie classique ne peut pas etre associee a une mission.')
        WHEN (SELECT code_mode FROM modes_jeu WHERE id_mode = NEW.id_mode) = 'STORY'
          AND NEW.id_mission IS NULL
        THEN RAISE(ABORT, 'Une partie histoire doit etre associee a une mission.')
      END;
    END
  ''';

  static const String partyModeInsertTrigger = '''
    CREATE TRIGGER IF NOT EXISTS trg_parties_mode_mission_insert
    BEFORE INSERT ON parties
    FOR EACH ROW
    BEGIN
      SELECT CASE
        WHEN (SELECT code_mode FROM modes_jeu WHERE id_mode = NEW.id_mode) = 'CLASSIC'
          AND NEW.id_mission IS NOT NULL
        THEN RAISE(ABORT, 'Une partie classique ne peut pas etre associee a une mission.')
        WHEN (SELECT code_mode FROM modes_jeu WHERE id_mode = NEW.id_mode) = 'STORY'
          AND NEW.id_mission IS NULL
        THEN RAISE(ABORT, 'Une partie histoire doit etre associee a une mission.')
      END;
    END
  ''';
}
