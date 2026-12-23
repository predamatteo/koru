/// Bit flags per [Profile.typeCombinations] — condizioni di attivazione.
abstract class ProfileType {
  static const int time = 1;
  static const int location = 2; // Phase 2
  static const int wifi = 4; // Phase 2
  static const int bluetooth = 8; // Phase 2
  static const int usageLimit = 16;
  static const int launchCount = 32;
  // 64 era `quickBlock`, ritirato con la tab Focus. Il bit resta RISERVATO:
  // `type_combinations` è persistito, quindi riusare 64 per una condizione
  // nuova la attiverebbe su eventuali profili storici che lo avevano acceso.
  static const int strictMode = 0x80000000;

  static bool hasType(int combinations, int type) => combinations & type != 0;
  static int addType(int combinations, int type) => combinations | type;
  static int removeType(int combinations, int type) => combinations & ~type;
}

/// Modalità di matching per le app associate al profilo.
abstract class BlockingMode {
  static const int blocklist = 0; // blocca le app selezionate
  static const int allowlist = 1; // blocca tutto tranne le app selezionate
}

/// Skip ("Apri comunque") che un profilo concede per sessione di blocco —
/// `Profile.skipAllowance`.
///
/// Il valore lo legge anche il lato nativo (`SkipAllowancePolicy.kt`), che ne
/// mirror-a la semantica: qui c'è il vocabolario, lì l'enforcement.
abstract class SkipAllowance {
  /// Nessun tetto: comportamento storico, ed è il default di un profilo nuovo.
  static const int unlimited = -1;

  /// Nessuno skip: il blocco è definitivo finché il profilo è attivo. È la
  /// forma "permanente", la stessa che ha un limite giornaliero esaurito.
  static const int none = 0;

  /// Le scelte offerte nell'editor, dalla più severa alla più permissiva.
  /// L'ordine È la scala: [isWeakening] ci legge la direzione del cambiamento.
  static const List<int> options = [none, 1, 2, 3, 5, unlimited];

  /// Passare da [from] a [to] INDEBOLISCE la protezione? Solo questa
  /// direzione passa dalla sfida di sblocco — alzare il tetto (o toglierlo)
  /// concede più vie d'uscita, abbassarlo ne toglie ed è sempre gratis.
  static bool isWeakening(int from, int to) => _rank(to) > _rank(from);

  /// `unlimited` è -1 ma è il valore PIÙ permissivo di tutti: senza questa
  /// normalizzazione un confronto numerico lo leggerebbe come il più severo,
  /// e togliere il tetto sarebbe l'unico indebolimento non gateato.
  static int _rank(int value) => value < 0 ? 1 << 30 : value;
}

/// L'elenco di app di un profilo, visto dal lato della protezione.
abstract class ProfileAppList {
  /// Passare da [from] a [to] lascia l'utente MENO protetto? Solo questa
  /// direzione passa dalla sfida.
  ///
  /// In blocklist l'elenco è ciò che è bloccato: togliere allenta. In allowlist
  /// è ciò che è permesso: AGGIUNGERE allenta. Con un'eccezione ai bordi: vuota,
  /// un'allowlist non blocca nulla, quindi svuotarla è l'allentamento massimo e
  /// riempirla da zero è un rafforzamento.
  static bool isWeakening(int mode, Set<String> from, Set<String> to) {
    if (mode != BlockingMode.allowlist) return from.difference(to).isNotEmpty;
    if (from.isEmpty) return false;
    return to.isEmpty || to.difference(from).isNotEmpty;
  }
}

/// Le regole a interruttore di un profilo, oltre ad app e siti.
class ProfileExtras {
  const ProfileExtras({
    this.muteNotifications = false,
    this.blockAdultSites = false,
    this.blockUnsupportedBrowsers = false,
  });

  static const none = ProfileExtras();

  final bool muteNotifications;
  final bool blockAdultSites;
  final bool blockUnsupportedBrowsers;

  /// Passare a [next] spegne almeno una regola?
  bool isWeakenedBy(ProfileExtras next) =>
      (muteNotifications && !next.muteNotifications) ||
      (blockAdultSites && !next.blockAdultSites) ||
      (blockUnsupportedBrowsers && !next.blockUnsupportedBrowsers);

  ProfileExtras copyWith({
    bool? muteNotifications,
    bool? blockAdultSites,
    bool? blockUnsupportedBrowsers,
  }) => ProfileExtras(
    muteNotifications: muteNotifications ?? this.muteNotifications,
    blockAdultSites: blockAdultSites ?? this.blockAdultSites,
    blockUnsupportedBrowsers:
        blockUnsupportedBrowsers ?? this.blockUnsupportedBrowsers,
  );
}

/// Valori speciali di [Profile.pausedUntil].
abstract class PausedUntil {
  static const int notPaused = 0;
  static const int disabledByUser = -1;
}
