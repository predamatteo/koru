// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeCombinationsMeta = const VerificationMeta(
    'typeCombinations',
  );
  @override
  late final GeneratedColumn<int> typeCombinations = GeneratedColumn<int>(
    'type_combinations',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _onConditionsMeta = const VerificationMeta(
    'onConditions',
  );
  @override
  late final GeneratedColumn<int> onConditions = GeneratedColumn<int>(
    'on_conditions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _operatorMeta = const VerificationMeta(
    'operator',
  );
  @override
  late final GeneratedColumn<int> operator = GeneratedColumn<int>(
    'operator',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dayFlagsMeta = const VerificationMeta(
    'dayFlags',
  );
  @override
  late final GeneratedColumn<int> dayFlags = GeneratedColumn<int>(
    'day_flags',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _blockNotificationsMeta =
      const VerificationMeta('blockNotifications');
  @override
  late final GeneratedColumn<bool> blockNotifications = GeneratedColumn<bool>(
    'block_notifications',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("block_notifications" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _blockLaunchMeta = const VerificationMeta(
    'blockLaunch',
  );
  @override
  late final GeneratedColumn<bool> blockLaunch = GeneratedColumn<bool>(
    'block_launch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("block_launch" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _addNewApplicationsMeta =
      const VerificationMeta('addNewApplications');
  @override
  late final GeneratedColumn<bool> addNewApplications = GeneratedColumn<bool>(
    'add_new_applications',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("add_new_applications" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastStartTimeMeta = const VerificationMeta(
    'lastStartTime',
  );
  @override
  late final GeneratedColumn<int> lastStartTime = GeneratedColumn<int>(
    'last_start_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _onUntilMeta = const VerificationMeta(
    'onUntil',
  );
  @override
  late final GeneratedColumn<int> onUntil = GeneratedColumn<int>(
    'on_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockedUntilMeta = const VerificationMeta(
    'lockedUntil',
  );
  @override
  late final GeneratedColumn<int> lockedUntil = GeneratedColumn<int>(
    'locked_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockAtMeta = const VerificationMeta('lockAt');
  @override
  late final GeneratedColumn<int> lockAt = GeneratedColumn<int>(
    'lock_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pausedUntilMeta = const VerificationMeta(
    'pausedUntil',
  );
  @override
  late final GeneratedColumn<int> pausedUntil = GeneratedColumn<int>(
    'paused_until',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _blockingModeMeta = const VerificationMeta(
    'blockingMode',
  );
  @override
  late final GeneratedColumn<int> blockingMode = GeneratedColumn<int>(
    'blocking_mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('NoIcon'),
  );
  static const VerificationMeta _blockUnsupportedBrowsersMeta =
      const VerificationMeta('blockUnsupportedBrowsers');
  @override
  late final GeneratedColumn<bool> blockUnsupportedBrowsers =
      GeneratedColumn<bool>(
        'block_unsupported_browsers',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("block_unsupported_browsers" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _blockAdultContentMeta = const VerificationMeta(
    'blockAdultContent',
  );
  @override
  late final GeneratedColumn<bool> blockAdultContent = GeneratedColumn<bool>(
    'block_adult_content',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("block_adult_content" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#5C8262'),
  );
  static const VerificationMeta _presetIdMeta = const VerificationMeta(
    'presetId',
  );
  @override
  late final GeneratedColumn<int> presetId = GeneratedColumn<int>(
    'preset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skipAllowanceMeta = const VerificationMeta(
    'skipAllowance',
  );
  @override
  late final GeneratedColumn<int> skipAllowance = GeneratedColumn<int>(
    'skip_allowance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    typeCombinations,
    onConditions,
    operator,
    dayFlags,
    blockNotifications,
    blockLaunch,
    addNewApplications,
    isEnabled,
    isLocked,
    lastStartTime,
    onUntil,
    lockedUntil,
    lockAt,
    pausedUntil,
    blockingMode,
    emoji,
    blockUnsupportedBrowsers,
    blockAdultContent,
    sortOrder,
    colorHex,
    presetId,
    skipAllowance,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('type_combinations')) {
      context.handle(
        _typeCombinationsMeta,
        typeCombinations.isAcceptableOrUnknown(
          data['type_combinations']!,
          _typeCombinationsMeta,
        ),
      );
    }
    if (data.containsKey('on_conditions')) {
      context.handle(
        _onConditionsMeta,
        onConditions.isAcceptableOrUnknown(
          data['on_conditions']!,
          _onConditionsMeta,
        ),
      );
    }
    if (data.containsKey('operator')) {
      context.handle(
        _operatorMeta,
        operator.isAcceptableOrUnknown(data['operator']!, _operatorMeta),
      );
    }
    if (data.containsKey('day_flags')) {
      context.handle(
        _dayFlagsMeta,
        dayFlags.isAcceptableOrUnknown(data['day_flags']!, _dayFlagsMeta),
      );
    }
    if (data.containsKey('block_notifications')) {
      context.handle(
        _blockNotificationsMeta,
        blockNotifications.isAcceptableOrUnknown(
          data['block_notifications']!,
          _blockNotificationsMeta,
        ),
      );
    }
    if (data.containsKey('block_launch')) {
      context.handle(
        _blockLaunchMeta,
        blockLaunch.isAcceptableOrUnknown(
          data['block_launch']!,
          _blockLaunchMeta,
        ),
      );
    }
    if (data.containsKey('add_new_applications')) {
      context.handle(
        _addNewApplicationsMeta,
        addNewApplications.isAcceptableOrUnknown(
          data['add_new_applications']!,
          _addNewApplicationsMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('last_start_time')) {
      context.handle(
        _lastStartTimeMeta,
        lastStartTime.isAcceptableOrUnknown(
          data['last_start_time']!,
          _lastStartTimeMeta,
        ),
      );
    }
    if (data.containsKey('on_until')) {
      context.handle(
        _onUntilMeta,
        onUntil.isAcceptableOrUnknown(data['on_until']!, _onUntilMeta),
      );
    }
    if (data.containsKey('locked_until')) {
      context.handle(
        _lockedUntilMeta,
        lockedUntil.isAcceptableOrUnknown(
          data['locked_until']!,
          _lockedUntilMeta,
        ),
      );
    }
    if (data.containsKey('lock_at')) {
      context.handle(
        _lockAtMeta,
        lockAt.isAcceptableOrUnknown(data['lock_at']!, _lockAtMeta),
      );
    }
    if (data.containsKey('paused_until')) {
      context.handle(
        _pausedUntilMeta,
        pausedUntil.isAcceptableOrUnknown(
          data['paused_until']!,
          _pausedUntilMeta,
        ),
      );
    }
    if (data.containsKey('blocking_mode')) {
      context.handle(
        _blockingModeMeta,
        blockingMode.isAcceptableOrUnknown(
          data['blocking_mode']!,
          _blockingModeMeta,
        ),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('block_unsupported_browsers')) {
      context.handle(
        _blockUnsupportedBrowsersMeta,
        blockUnsupportedBrowsers.isAcceptableOrUnknown(
          data['block_unsupported_browsers']!,
          _blockUnsupportedBrowsersMeta,
        ),
      );
    }
    if (data.containsKey('block_adult_content')) {
      context.handle(
        _blockAdultContentMeta,
        blockAdultContent.isAcceptableOrUnknown(
          data['block_adult_content']!,
          _blockAdultContentMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('preset_id')) {
      context.handle(
        _presetIdMeta,
        presetId.isAcceptableOrUnknown(data['preset_id']!, _presetIdMeta),
      );
    }
    if (data.containsKey('skip_allowance')) {
      context.handle(
        _skipAllowanceMeta,
        skipAllowance.isAcceptableOrUnknown(
          data['skip_allowance']!,
          _skipAllowanceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      typeCombinations: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_combinations'],
      )!,
      onConditions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}on_conditions'],
      )!,
      operator: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operator'],
      )!,
      dayFlags: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_flags'],
      )!,
      blockNotifications: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}block_notifications'],
      )!,
      blockLaunch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}block_launch'],
      )!,
      addNewApplications: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}add_new_applications'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      lastStartTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_start_time'],
      )!,
      onUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}on_until'],
      )!,
      lockedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}locked_until'],
      )!,
      lockAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lock_at'],
      )!,
      pausedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_until'],
      )!,
      blockingMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blocking_mode'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      blockUnsupportedBrowsers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}block_unsupported_browsers'],
      )!,
      blockAdultContent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}block_adult_content'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      presetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preset_id'],
      ),
      skipAllowance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skip_allowance'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final int id;
  final String title;
  final int typeCombinations;
  final int onConditions;
  final int operator;
  final int dayFlags;
  final bool blockNotifications;
  final bool blockLaunch;
  final bool addNewApplications;
  final bool isEnabled;
  final bool isLocked;
  final int lastStartTime;
  final int onUntil;
  final int lockedUntil;
  final int lockAt;
  final int pausedUntil;
  final int blockingMode;
  final String emoji;
  final bool blockUnsupportedBrowsers;
  final bool blockAdultContent;
  final int sortOrder;
  final String colorHex;
  final int? presetId;

  /// Quanti "Apri comunque" il profilo concede per SESSIONE di blocco
  /// (= per finestra di attivazione; senza fasce orarie la sessione è il
  /// giorno). Semantica dei valori, letta identica da Drift e dal nativo:
  ///
  ///   -1  illimitati — comportamento storico, ed è il default: un profilo
  ///       che esisteva prima di questa colonna non cambia di una virgola.
  ///    0  NESSUNO skip: il blocco è permanente finché il profilo è attivo.
  ///       L'overlay non mostra il countdown, mostra il lucchetto — la
  ///       stessa forma del cap giornaliero strict.
  ///   >0  massimo di skip concessi nella sessione corrente. Esauriti,
  ///       l'overlay diventa quello del caso 0 fino alla sessione dopo.
  ///
  /// Il conteggio degli skip consumati NON sta qui: vive lato nativo in
  /// `SkipAllowanceStore` (file, cross-process). Questa colonna è solo la
  /// regola, che il nativo legge — vedi `DbSchema.Profiles.SKIP_ALLOWANCE`.
  final int skipAllowance;
  const Profile({
    required this.id,
    required this.title,
    required this.typeCombinations,
    required this.onConditions,
    required this.operator,
    required this.dayFlags,
    required this.blockNotifications,
    required this.blockLaunch,
    required this.addNewApplications,
    required this.isEnabled,
    required this.isLocked,
    required this.lastStartTime,
    required this.onUntil,
    required this.lockedUntil,
    required this.lockAt,
    required this.pausedUntil,
    required this.blockingMode,
    required this.emoji,
    required this.blockUnsupportedBrowsers,
    required this.blockAdultContent,
    required this.sortOrder,
    required this.colorHex,
    this.presetId,
    required this.skipAllowance,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['type_combinations'] = Variable<int>(typeCombinations);
    map['on_conditions'] = Variable<int>(onConditions);
    map['operator'] = Variable<int>(operator);
    map['day_flags'] = Variable<int>(dayFlags);
    map['block_notifications'] = Variable<bool>(blockNotifications);
    map['block_launch'] = Variable<bool>(blockLaunch);
    map['add_new_applications'] = Variable<bool>(addNewApplications);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['is_locked'] = Variable<bool>(isLocked);
    map['last_start_time'] = Variable<int>(lastStartTime);
    map['on_until'] = Variable<int>(onUntil);
    map['locked_until'] = Variable<int>(lockedUntil);
    map['lock_at'] = Variable<int>(lockAt);
    map['paused_until'] = Variable<int>(pausedUntil);
    map['blocking_mode'] = Variable<int>(blockingMode);
    map['emoji'] = Variable<String>(emoji);
    map['block_unsupported_browsers'] = Variable<bool>(
      blockUnsupportedBrowsers,
    );
    map['block_adult_content'] = Variable<bool>(blockAdultContent);
    map['sort_order'] = Variable<int>(sortOrder);
    map['color_hex'] = Variable<String>(colorHex);
    if (!nullToAbsent || presetId != null) {
      map['preset_id'] = Variable<int>(presetId);
    }
    map['skip_allowance'] = Variable<int>(skipAllowance);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      title: Value(title),
      typeCombinations: Value(typeCombinations),
      onConditions: Value(onConditions),
      operator: Value(operator),
      dayFlags: Value(dayFlags),
      blockNotifications: Value(blockNotifications),
      blockLaunch: Value(blockLaunch),
      addNewApplications: Value(addNewApplications),
      isEnabled: Value(isEnabled),
      isLocked: Value(isLocked),
      lastStartTime: Value(lastStartTime),
      onUntil: Value(onUntil),
      lockedUntil: Value(lockedUntil),
      lockAt: Value(lockAt),
      pausedUntil: Value(pausedUntil),
      blockingMode: Value(blockingMode),
      emoji: Value(emoji),
      blockUnsupportedBrowsers: Value(blockUnsupportedBrowsers),
      blockAdultContent: Value(blockAdultContent),
      sortOrder: Value(sortOrder),
      colorHex: Value(colorHex),
      presetId: presetId == null && nullToAbsent
          ? const Value.absent()
          : Value(presetId),
      skipAllowance: Value(skipAllowance),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      typeCombinations: serializer.fromJson<int>(json['typeCombinations']),
      onConditions: serializer.fromJson<int>(json['onConditions']),
      operator: serializer.fromJson<int>(json['operator']),
      dayFlags: serializer.fromJson<int>(json['dayFlags']),
      blockNotifications: serializer.fromJson<bool>(json['blockNotifications']),
      blockLaunch: serializer.fromJson<bool>(json['blockLaunch']),
      addNewApplications: serializer.fromJson<bool>(json['addNewApplications']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      lastStartTime: serializer.fromJson<int>(json['lastStartTime']),
      onUntil: serializer.fromJson<int>(json['onUntil']),
      lockedUntil: serializer.fromJson<int>(json['lockedUntil']),
      lockAt: serializer.fromJson<int>(json['lockAt']),
      pausedUntil: serializer.fromJson<int>(json['pausedUntil']),
      blockingMode: serializer.fromJson<int>(json['blockingMode']),
      emoji: serializer.fromJson<String>(json['emoji']),
      blockUnsupportedBrowsers: serializer.fromJson<bool>(
        json['blockUnsupportedBrowsers'],
      ),
      blockAdultContent: serializer.fromJson<bool>(json['blockAdultContent']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      presetId: serializer.fromJson<int?>(json['presetId']),
      skipAllowance: serializer.fromJson<int>(json['skipAllowance']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'typeCombinations': serializer.toJson<int>(typeCombinations),
      'onConditions': serializer.toJson<int>(onConditions),
      'operator': serializer.toJson<int>(operator),
      'dayFlags': serializer.toJson<int>(dayFlags),
      'blockNotifications': serializer.toJson<bool>(blockNotifications),
      'blockLaunch': serializer.toJson<bool>(blockLaunch),
      'addNewApplications': serializer.toJson<bool>(addNewApplications),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'isLocked': serializer.toJson<bool>(isLocked),
      'lastStartTime': serializer.toJson<int>(lastStartTime),
      'onUntil': serializer.toJson<int>(onUntil),
      'lockedUntil': serializer.toJson<int>(lockedUntil),
      'lockAt': serializer.toJson<int>(lockAt),
      'pausedUntil': serializer.toJson<int>(pausedUntil),
      'blockingMode': serializer.toJson<int>(blockingMode),
      'emoji': serializer.toJson<String>(emoji),
      'blockUnsupportedBrowsers': serializer.toJson<bool>(
        blockUnsupportedBrowsers,
      ),
      'blockAdultContent': serializer.toJson<bool>(blockAdultContent),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'colorHex': serializer.toJson<String>(colorHex),
      'presetId': serializer.toJson<int?>(presetId),
      'skipAllowance': serializer.toJson<int>(skipAllowance),
    };
  }

  Profile copyWith({
    int? id,
    String? title,
    int? typeCombinations,
    int? onConditions,
    int? operator,
    int? dayFlags,
    bool? blockNotifications,
    bool? blockLaunch,
    bool? addNewApplications,
    bool? isEnabled,
    bool? isLocked,
    int? lastStartTime,
    int? onUntil,
    int? lockedUntil,
    int? lockAt,
    int? pausedUntil,
    int? blockingMode,
    String? emoji,
    bool? blockUnsupportedBrowsers,
    bool? blockAdultContent,
    int? sortOrder,
    String? colorHex,
    Value<int?> presetId = const Value.absent(),
    int? skipAllowance,
  }) => Profile(
    id: id ?? this.id,
    title: title ?? this.title,
    typeCombinations: typeCombinations ?? this.typeCombinations,
    onConditions: onConditions ?? this.onConditions,
    operator: operator ?? this.operator,
    dayFlags: dayFlags ?? this.dayFlags,
    blockNotifications: blockNotifications ?? this.blockNotifications,
    blockLaunch: blockLaunch ?? this.blockLaunch,
    addNewApplications: addNewApplications ?? this.addNewApplications,
    isEnabled: isEnabled ?? this.isEnabled,
    isLocked: isLocked ?? this.isLocked,
    lastStartTime: lastStartTime ?? this.lastStartTime,
    onUntil: onUntil ?? this.onUntil,
    lockedUntil: lockedUntil ?? this.lockedUntil,
    lockAt: lockAt ?? this.lockAt,
    pausedUntil: pausedUntil ?? this.pausedUntil,
    blockingMode: blockingMode ?? this.blockingMode,
    emoji: emoji ?? this.emoji,
    blockUnsupportedBrowsers:
        blockUnsupportedBrowsers ?? this.blockUnsupportedBrowsers,
    blockAdultContent: blockAdultContent ?? this.blockAdultContent,
    sortOrder: sortOrder ?? this.sortOrder,
    colorHex: colorHex ?? this.colorHex,
    presetId: presetId.present ? presetId.value : this.presetId,
    skipAllowance: skipAllowance ?? this.skipAllowance,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      typeCombinations: data.typeCombinations.present
          ? data.typeCombinations.value
          : this.typeCombinations,
      onConditions: data.onConditions.present
          ? data.onConditions.value
          : this.onConditions,
      operator: data.operator.present ? data.operator.value : this.operator,
      dayFlags: data.dayFlags.present ? data.dayFlags.value : this.dayFlags,
      blockNotifications: data.blockNotifications.present
          ? data.blockNotifications.value
          : this.blockNotifications,
      blockLaunch: data.blockLaunch.present
          ? data.blockLaunch.value
          : this.blockLaunch,
      addNewApplications: data.addNewApplications.present
          ? data.addNewApplications.value
          : this.addNewApplications,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      lastStartTime: data.lastStartTime.present
          ? data.lastStartTime.value
          : this.lastStartTime,
      onUntil: data.onUntil.present ? data.onUntil.value : this.onUntil,
      lockedUntil: data.lockedUntil.present
          ? data.lockedUntil.value
          : this.lockedUntil,
      lockAt: data.lockAt.present ? data.lockAt.value : this.lockAt,
      pausedUntil: data.pausedUntil.present
          ? data.pausedUntil.value
          : this.pausedUntil,
      blockingMode: data.blockingMode.present
          ? data.blockingMode.value
          : this.blockingMode,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      blockUnsupportedBrowsers: data.blockUnsupportedBrowsers.present
          ? data.blockUnsupportedBrowsers.value
          : this.blockUnsupportedBrowsers,
      blockAdultContent: data.blockAdultContent.present
          ? data.blockAdultContent.value
          : this.blockAdultContent,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      presetId: data.presetId.present ? data.presetId.value : this.presetId,
      skipAllowance: data.skipAllowance.present
          ? data.skipAllowance.value
          : this.skipAllowance,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCombinations: $typeCombinations, ')
          ..write('onConditions: $onConditions, ')
          ..write('operator: $operator, ')
          ..write('dayFlags: $dayFlags, ')
          ..write('blockNotifications: $blockNotifications, ')
          ..write('blockLaunch: $blockLaunch, ')
          ..write('addNewApplications: $addNewApplications, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isLocked: $isLocked, ')
          ..write('lastStartTime: $lastStartTime, ')
          ..write('onUntil: $onUntil, ')
          ..write('lockedUntil: $lockedUntil, ')
          ..write('lockAt: $lockAt, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('blockingMode: $blockingMode, ')
          ..write('emoji: $emoji, ')
          ..write('blockUnsupportedBrowsers: $blockUnsupportedBrowsers, ')
          ..write('blockAdultContent: $blockAdultContent, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('colorHex: $colorHex, ')
          ..write('presetId: $presetId, ')
          ..write('skipAllowance: $skipAllowance')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    typeCombinations,
    onConditions,
    operator,
    dayFlags,
    blockNotifications,
    blockLaunch,
    addNewApplications,
    isEnabled,
    isLocked,
    lastStartTime,
    onUntil,
    lockedUntil,
    lockAt,
    pausedUntil,
    blockingMode,
    emoji,
    blockUnsupportedBrowsers,
    blockAdultContent,
    sortOrder,
    colorHex,
    presetId,
    skipAllowance,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.title == this.title &&
          other.typeCombinations == this.typeCombinations &&
          other.onConditions == this.onConditions &&
          other.operator == this.operator &&
          other.dayFlags == this.dayFlags &&
          other.blockNotifications == this.blockNotifications &&
          other.blockLaunch == this.blockLaunch &&
          other.addNewApplications == this.addNewApplications &&
          other.isEnabled == this.isEnabled &&
          other.isLocked == this.isLocked &&
          other.lastStartTime == this.lastStartTime &&
          other.onUntil == this.onUntil &&
          other.lockedUntil == this.lockedUntil &&
          other.lockAt == this.lockAt &&
          other.pausedUntil == this.pausedUntil &&
          other.blockingMode == this.blockingMode &&
          other.emoji == this.emoji &&
          other.blockUnsupportedBrowsers == this.blockUnsupportedBrowsers &&
          other.blockAdultContent == this.blockAdultContent &&
          other.sortOrder == this.sortOrder &&
          other.colorHex == this.colorHex &&
          other.presetId == this.presetId &&
          other.skipAllowance == this.skipAllowance);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> typeCombinations;
  final Value<int> onConditions;
  final Value<int> operator;
  final Value<int> dayFlags;
  final Value<bool> blockNotifications;
  final Value<bool> blockLaunch;
  final Value<bool> addNewApplications;
  final Value<bool> isEnabled;
  final Value<bool> isLocked;
  final Value<int> lastStartTime;
  final Value<int> onUntil;
  final Value<int> lockedUntil;
  final Value<int> lockAt;
  final Value<int> pausedUntil;
  final Value<int> blockingMode;
  final Value<String> emoji;
  final Value<bool> blockUnsupportedBrowsers;
  final Value<bool> blockAdultContent;
  final Value<int> sortOrder;
  final Value<String> colorHex;
  final Value<int?> presetId;
  final Value<int> skipAllowance;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.typeCombinations = const Value.absent(),
    this.onConditions = const Value.absent(),
    this.operator = const Value.absent(),
    this.dayFlags = const Value.absent(),
    this.blockNotifications = const Value.absent(),
    this.blockLaunch = const Value.absent(),
    this.addNewApplications = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.lastStartTime = const Value.absent(),
    this.onUntil = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.lockAt = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.blockingMode = const Value.absent(),
    this.emoji = const Value.absent(),
    this.blockUnsupportedBrowsers = const Value.absent(),
    this.blockAdultContent = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.presetId = const Value.absent(),
    this.skipAllowance = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.typeCombinations = const Value.absent(),
    this.onConditions = const Value.absent(),
    this.operator = const Value.absent(),
    this.dayFlags = const Value.absent(),
    this.blockNotifications = const Value.absent(),
    this.blockLaunch = const Value.absent(),
    this.addNewApplications = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.lastStartTime = const Value.absent(),
    this.onUntil = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.lockAt = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.blockingMode = const Value.absent(),
    this.emoji = const Value.absent(),
    this.blockUnsupportedBrowsers = const Value.absent(),
    this.blockAdultContent = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.presetId = const Value.absent(),
    this.skipAllowance = const Value.absent(),
  });
  static Insertable<Profile> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? typeCombinations,
    Expression<int>? onConditions,
    Expression<int>? operator,
    Expression<int>? dayFlags,
    Expression<bool>? blockNotifications,
    Expression<bool>? blockLaunch,
    Expression<bool>? addNewApplications,
    Expression<bool>? isEnabled,
    Expression<bool>? isLocked,
    Expression<int>? lastStartTime,
    Expression<int>? onUntil,
    Expression<int>? lockedUntil,
    Expression<int>? lockAt,
    Expression<int>? pausedUntil,
    Expression<int>? blockingMode,
    Expression<String>? emoji,
    Expression<bool>? blockUnsupportedBrowsers,
    Expression<bool>? blockAdultContent,
    Expression<int>? sortOrder,
    Expression<String>? colorHex,
    Expression<int>? presetId,
    Expression<int>? skipAllowance,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (typeCombinations != null) 'type_combinations': typeCombinations,
      if (onConditions != null) 'on_conditions': onConditions,
      if (operator != null) 'operator': operator,
      if (dayFlags != null) 'day_flags': dayFlags,
      if (blockNotifications != null) 'block_notifications': blockNotifications,
      if (blockLaunch != null) 'block_launch': blockLaunch,
      if (addNewApplications != null)
        'add_new_applications': addNewApplications,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (isLocked != null) 'is_locked': isLocked,
      if (lastStartTime != null) 'last_start_time': lastStartTime,
      if (onUntil != null) 'on_until': onUntil,
      if (lockedUntil != null) 'locked_until': lockedUntil,
      if (lockAt != null) 'lock_at': lockAt,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (blockingMode != null) 'blocking_mode': blockingMode,
      if (emoji != null) 'emoji': emoji,
      if (blockUnsupportedBrowsers != null)
        'block_unsupported_browsers': blockUnsupportedBrowsers,
      if (blockAdultContent != null) 'block_adult_content': blockAdultContent,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (colorHex != null) 'color_hex': colorHex,
      if (presetId != null) 'preset_id': presetId,
      if (skipAllowance != null) 'skip_allowance': skipAllowance,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? typeCombinations,
    Value<int>? onConditions,
    Value<int>? operator,
    Value<int>? dayFlags,
    Value<bool>? blockNotifications,
    Value<bool>? blockLaunch,
    Value<bool>? addNewApplications,
    Value<bool>? isEnabled,
    Value<bool>? isLocked,
    Value<int>? lastStartTime,
    Value<int>? onUntil,
    Value<int>? lockedUntil,
    Value<int>? lockAt,
    Value<int>? pausedUntil,
    Value<int>? blockingMode,
    Value<String>? emoji,
    Value<bool>? blockUnsupportedBrowsers,
    Value<bool>? blockAdultContent,
    Value<int>? sortOrder,
    Value<String>? colorHex,
    Value<int?>? presetId,
    Value<int>? skipAllowance,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      typeCombinations: typeCombinations ?? this.typeCombinations,
      onConditions: onConditions ?? this.onConditions,
      operator: operator ?? this.operator,
      dayFlags: dayFlags ?? this.dayFlags,
      blockNotifications: blockNotifications ?? this.blockNotifications,
      blockLaunch: blockLaunch ?? this.blockLaunch,
      addNewApplications: addNewApplications ?? this.addNewApplications,
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
      lastStartTime: lastStartTime ?? this.lastStartTime,
      onUntil: onUntil ?? this.onUntil,
      lockedUntil: lockedUntil ?? this.lockedUntil,
      lockAt: lockAt ?? this.lockAt,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      blockingMode: blockingMode ?? this.blockingMode,
      emoji: emoji ?? this.emoji,
      blockUnsupportedBrowsers:
          blockUnsupportedBrowsers ?? this.blockUnsupportedBrowsers,
      blockAdultContent: blockAdultContent ?? this.blockAdultContent,
      sortOrder: sortOrder ?? this.sortOrder,
      colorHex: colorHex ?? this.colorHex,
      presetId: presetId ?? this.presetId,
      skipAllowance: skipAllowance ?? this.skipAllowance,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (typeCombinations.present) {
      map['type_combinations'] = Variable<int>(typeCombinations.value);
    }
    if (onConditions.present) {
      map['on_conditions'] = Variable<int>(onConditions.value);
    }
    if (operator.present) {
      map['operator'] = Variable<int>(operator.value);
    }
    if (dayFlags.present) {
      map['day_flags'] = Variable<int>(dayFlags.value);
    }
    if (blockNotifications.present) {
      map['block_notifications'] = Variable<bool>(blockNotifications.value);
    }
    if (blockLaunch.present) {
      map['block_launch'] = Variable<bool>(blockLaunch.value);
    }
    if (addNewApplications.present) {
      map['add_new_applications'] = Variable<bool>(addNewApplications.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (lastStartTime.present) {
      map['last_start_time'] = Variable<int>(lastStartTime.value);
    }
    if (onUntil.present) {
      map['on_until'] = Variable<int>(onUntil.value);
    }
    if (lockedUntil.present) {
      map['locked_until'] = Variable<int>(lockedUntil.value);
    }
    if (lockAt.present) {
      map['lock_at'] = Variable<int>(lockAt.value);
    }
    if (pausedUntil.present) {
      map['paused_until'] = Variable<int>(pausedUntil.value);
    }
    if (blockingMode.present) {
      map['blocking_mode'] = Variable<int>(blockingMode.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (blockUnsupportedBrowsers.present) {
      map['block_unsupported_browsers'] = Variable<bool>(
        blockUnsupportedBrowsers.value,
      );
    }
    if (blockAdultContent.present) {
      map['block_adult_content'] = Variable<bool>(blockAdultContent.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (presetId.present) {
      map['preset_id'] = Variable<int>(presetId.value);
    }
    if (skipAllowance.present) {
      map['skip_allowance'] = Variable<int>(skipAllowance.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('typeCombinations: $typeCombinations, ')
          ..write('onConditions: $onConditions, ')
          ..write('operator: $operator, ')
          ..write('dayFlags: $dayFlags, ')
          ..write('blockNotifications: $blockNotifications, ')
          ..write('blockLaunch: $blockLaunch, ')
          ..write('addNewApplications: $addNewApplications, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isLocked: $isLocked, ')
          ..write('lastStartTime: $lastStartTime, ')
          ..write('onUntil: $onUntil, ')
          ..write('lockedUntil: $lockedUntil, ')
          ..write('lockAt: $lockAt, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('blockingMode: $blockingMode, ')
          ..write('emoji: $emoji, ')
          ..write('blockUnsupportedBrowsers: $blockUnsupportedBrowsers, ')
          ..write('blockAdultContent: $blockAdultContent, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('colorHex: $colorHex, ')
          ..write('presetId: $presetId, ')
          ..write('skipAllowance: $skipAllowance')
          ..write(')'))
        .toString();
  }
}

class $ApplicationsTable extends Applications
    with TableInfo<$ApplicationsTable, Application> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelForSearchMeta = const VerificationMeta(
    'labelForSearch',
  );
  @override
  late final GeneratedColumn<String> labelForSearch = GeneratedColumn<String>(
    'label_for_search',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isUninstalledMeta = const VerificationMeta(
    'isUninstalled',
  );
  @override
  late final GeneratedColumn<bool> isUninstalled = GeneratedColumn<bool>(
    'is_uninstalled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_uninstalled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageName,
    label,
    labelForSearch,
    isUninstalled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Application> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('label_for_search')) {
      context.handle(
        _labelForSearchMeta,
        labelForSearch.isAcceptableOrUnknown(
          data['label_for_search']!,
          _labelForSearchMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_labelForSearchMeta);
    }
    if (data.containsKey('is_uninstalled')) {
      context.handle(
        _isUninstalledMeta,
        isUninstalled.isAcceptableOrUnknown(
          data['is_uninstalled']!,
          _isUninstalledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageName};
  @override
  Application map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Application(
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      labelForSearch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_for_search'],
      )!,
      isUninstalled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_uninstalled'],
      )!,
    );
  }

  @override
  $ApplicationsTable createAlias(String alias) {
    return $ApplicationsTable(attachedDatabase, alias);
  }
}

class Application extends DataClass implements Insertable<Application> {
  final String packageName;
  final String label;
  final String labelForSearch;
  final bool isUninstalled;
  const Application({
    required this.packageName,
    required this.label,
    required this.labelForSearch,
    required this.isUninstalled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_name'] = Variable<String>(packageName);
    map['label'] = Variable<String>(label);
    map['label_for_search'] = Variable<String>(labelForSearch);
    map['is_uninstalled'] = Variable<bool>(isUninstalled);
    return map;
  }

  ApplicationsCompanion toCompanion(bool nullToAbsent) {
    return ApplicationsCompanion(
      packageName: Value(packageName),
      label: Value(label),
      labelForSearch: Value(labelForSearch),
      isUninstalled: Value(isUninstalled),
    );
  }

  factory Application.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Application(
      packageName: serializer.fromJson<String>(json['packageName']),
      label: serializer.fromJson<String>(json['label']),
      labelForSearch: serializer.fromJson<String>(json['labelForSearch']),
      isUninstalled: serializer.fromJson<bool>(json['isUninstalled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageName': serializer.toJson<String>(packageName),
      'label': serializer.toJson<String>(label),
      'labelForSearch': serializer.toJson<String>(labelForSearch),
      'isUninstalled': serializer.toJson<bool>(isUninstalled),
    };
  }

  Application copyWith({
    String? packageName,
    String? label,
    String? labelForSearch,
    bool? isUninstalled,
  }) => Application(
    packageName: packageName ?? this.packageName,
    label: label ?? this.label,
    labelForSearch: labelForSearch ?? this.labelForSearch,
    isUninstalled: isUninstalled ?? this.isUninstalled,
  );
  Application copyWithCompanion(ApplicationsCompanion data) {
    return Application(
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      label: data.label.present ? data.label.value : this.label,
      labelForSearch: data.labelForSearch.present
          ? data.labelForSearch.value
          : this.labelForSearch,
      isUninstalled: data.isUninstalled.present
          ? data.isUninstalled.value
          : this.isUninstalled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Application(')
          ..write('packageName: $packageName, ')
          ..write('label: $label, ')
          ..write('labelForSearch: $labelForSearch, ')
          ..write('isUninstalled: $isUninstalled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(packageName, label, labelForSearch, isUninstalled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Application &&
          other.packageName == this.packageName &&
          other.label == this.label &&
          other.labelForSearch == this.labelForSearch &&
          other.isUninstalled == this.isUninstalled);
}

class ApplicationsCompanion extends UpdateCompanion<Application> {
  final Value<String> packageName;
  final Value<String> label;
  final Value<String> labelForSearch;
  final Value<bool> isUninstalled;
  final Value<int> rowid;
  const ApplicationsCompanion({
    this.packageName = const Value.absent(),
    this.label = const Value.absent(),
    this.labelForSearch = const Value.absent(),
    this.isUninstalled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ApplicationsCompanion.insert({
    required String packageName,
    required String label,
    required String labelForSearch,
    this.isUninstalled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       label = Value(label),
       labelForSearch = Value(labelForSearch);
  static Insertable<Application> custom({
    Expression<String>? packageName,
    Expression<String>? label,
    Expression<String>? labelForSearch,
    Expression<bool>? isUninstalled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageName != null) 'package_name': packageName,
      if (label != null) 'label': label,
      if (labelForSearch != null) 'label_for_search': labelForSearch,
      if (isUninstalled != null) 'is_uninstalled': isUninstalled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ApplicationsCompanion copyWith({
    Value<String>? packageName,
    Value<String>? label,
    Value<String>? labelForSearch,
    Value<bool>? isUninstalled,
    Value<int>? rowid,
  }) {
    return ApplicationsCompanion(
      packageName: packageName ?? this.packageName,
      label: label ?? this.label,
      labelForSearch: labelForSearch ?? this.labelForSearch,
      isUninstalled: isUninstalled ?? this.isUninstalled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (labelForSearch.present) {
      map['label_for_search'] = Variable<String>(labelForSearch.value);
    }
    if (isUninstalled.present) {
      map['is_uninstalled'] = Variable<bool>(isUninstalled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationsCompanion(')
          ..write('packageName: $packageName, ')
          ..write('label: $label, ')
          ..write('labelForSearch: $labelForSearch, ')
          ..write('isUninstalled: $isUninstalled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppProfileRelationsTable extends AppProfileRelations
    with TableInfo<$AppProfileRelationsTable, AppProfileRelation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppProfileRelationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _overlayConfigJsonMeta = const VerificationMeta(
    'overlayConfigJson',
  );
  @override
  late final GeneratedColumn<String> overlayConfigJson =
      GeneratedColumn<String>(
        'overlay_config_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _blockedSectionsJsonMeta =
      const VerificationMeta('blockedSectionsJson');
  @override
  late final GeneratedColumn<String> blockedSectionsJson =
      GeneratedColumn<String>(
        'blocked_sections_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    packageName,
    isEnabled,
    overlayConfigJson,
    blockedSectionsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_profile_relations';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppProfileRelation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('overlay_config_json')) {
      context.handle(
        _overlayConfigJsonMeta,
        overlayConfigJson.isAcceptableOrUnknown(
          data['overlay_config_json']!,
          _overlayConfigJsonMeta,
        ),
      );
    }
    if (data.containsKey('blocked_sections_json')) {
      context.handle(
        _blockedSectionsJsonMeta,
        blockedSectionsJson.isAcceptableOrUnknown(
          data['blocked_sections_json']!,
          _blockedSectionsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppProfileRelation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppProfileRelation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      overlayConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overlay_config_json'],
      ),
      blockedSectionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocked_sections_json'],
      ),
    );
  }

  @override
  $AppProfileRelationsTable createAlias(String alias) {
    return $AppProfileRelationsTable(attachedDatabase, alias);
  }
}

class AppProfileRelation extends DataClass
    implements Insertable<AppProfileRelation> {
  final int id;
  final int profileId;
  final String packageName;
  final bool isEnabled;
  final String? overlayConfigJson;
  final String? blockedSectionsJson;
  const AppProfileRelation({
    required this.id,
    required this.profileId,
    required this.packageName,
    required this.isEnabled,
    this.overlayConfigJson,
    this.blockedSectionsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['package_name'] = Variable<String>(packageName);
    map['is_enabled'] = Variable<bool>(isEnabled);
    if (!nullToAbsent || overlayConfigJson != null) {
      map['overlay_config_json'] = Variable<String>(overlayConfigJson);
    }
    if (!nullToAbsent || blockedSectionsJson != null) {
      map['blocked_sections_json'] = Variable<String>(blockedSectionsJson);
    }
    return map;
  }

  AppProfileRelationsCompanion toCompanion(bool nullToAbsent) {
    return AppProfileRelationsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      packageName: Value(packageName),
      isEnabled: Value(isEnabled),
      overlayConfigJson: overlayConfigJson == null && nullToAbsent
          ? const Value.absent()
          : Value(overlayConfigJson),
      blockedSectionsJson: blockedSectionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(blockedSectionsJson),
    );
  }

  factory AppProfileRelation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppProfileRelation(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      packageName: serializer.fromJson<String>(json['packageName']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      overlayConfigJson: serializer.fromJson<String?>(
        json['overlayConfigJson'],
      ),
      blockedSectionsJson: serializer.fromJson<String?>(
        json['blockedSectionsJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'packageName': serializer.toJson<String>(packageName),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'overlayConfigJson': serializer.toJson<String?>(overlayConfigJson),
      'blockedSectionsJson': serializer.toJson<String?>(blockedSectionsJson),
    };
  }

  AppProfileRelation copyWith({
    int? id,
    int? profileId,
    String? packageName,
    bool? isEnabled,
    Value<String?> overlayConfigJson = const Value.absent(),
    Value<String?> blockedSectionsJson = const Value.absent(),
  }) => AppProfileRelation(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    packageName: packageName ?? this.packageName,
    isEnabled: isEnabled ?? this.isEnabled,
    overlayConfigJson: overlayConfigJson.present
        ? overlayConfigJson.value
        : this.overlayConfigJson,
    blockedSectionsJson: blockedSectionsJson.present
        ? blockedSectionsJson.value
        : this.blockedSectionsJson,
  );
  AppProfileRelation copyWithCompanion(AppProfileRelationsCompanion data) {
    return AppProfileRelation(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      overlayConfigJson: data.overlayConfigJson.present
          ? data.overlayConfigJson.value
          : this.overlayConfigJson,
      blockedSectionsJson: data.blockedSectionsJson.present
          ? data.blockedSectionsJson.value
          : this.blockedSectionsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppProfileRelation(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('packageName: $packageName, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('overlayConfigJson: $overlayConfigJson, ')
          ..write('blockedSectionsJson: $blockedSectionsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    packageName,
    isEnabled,
    overlayConfigJson,
    blockedSectionsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppProfileRelation &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.packageName == this.packageName &&
          other.isEnabled == this.isEnabled &&
          other.overlayConfigJson == this.overlayConfigJson &&
          other.blockedSectionsJson == this.blockedSectionsJson);
}

class AppProfileRelationsCompanion extends UpdateCompanion<AppProfileRelation> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> packageName;
  final Value<bool> isEnabled;
  final Value<String?> overlayConfigJson;
  final Value<String?> blockedSectionsJson;
  const AppProfileRelationsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.packageName = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.overlayConfigJson = const Value.absent(),
    this.blockedSectionsJson = const Value.absent(),
  });
  AppProfileRelationsCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String packageName,
    this.isEnabled = const Value.absent(),
    this.overlayConfigJson = const Value.absent(),
    this.blockedSectionsJson = const Value.absent(),
  }) : profileId = Value(profileId),
       packageName = Value(packageName);
  static Insertable<AppProfileRelation> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? packageName,
    Expression<bool>? isEnabled,
    Expression<String>? overlayConfigJson,
    Expression<String>? blockedSectionsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (packageName != null) 'package_name': packageName,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (overlayConfigJson != null) 'overlay_config_json': overlayConfigJson,
      if (blockedSectionsJson != null)
        'blocked_sections_json': blockedSectionsJson,
    });
  }

  AppProfileRelationsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? packageName,
    Value<bool>? isEnabled,
    Value<String?>? overlayConfigJson,
    Value<String?>? blockedSectionsJson,
  }) {
    return AppProfileRelationsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      packageName: packageName ?? this.packageName,
      isEnabled: isEnabled ?? this.isEnabled,
      overlayConfigJson: overlayConfigJson ?? this.overlayConfigJson,
      blockedSectionsJson: blockedSectionsJson ?? this.blockedSectionsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (overlayConfigJson.present) {
      map['overlay_config_json'] = Variable<String>(overlayConfigJson.value);
    }
    if (blockedSectionsJson.present) {
      map['blocked_sections_json'] = Variable<String>(
        blockedSectionsJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppProfileRelationsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('packageName: $packageName, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('overlayConfigJson: $overlayConfigJson, ')
          ..write('blockedSectionsJson: $blockedSectionsJson')
          ..write(')'))
        .toString();
  }
}

class $WebsiteRulesTable extends WebsiteRules
    with TableInfo<$WebsiteRulesTable, WebsiteRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WebsiteRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockingTypeMeta = const VerificationMeta(
    'blockingType',
  );
  @override
  late final GeneratedColumn<int> blockingType = GeneratedColumn<int>(
    'blocking_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isAnywhereInUrlMeta = const VerificationMeta(
    'isAnywhereInUrl',
  );
  @override
  late final GeneratedColumn<bool> isAnywhereInUrl = GeneratedColumn<bool>(
    'is_anywhere_in_url',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_anywhere_in_url" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    blockingType,
    isAnywhereInUrl,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'website_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<WebsiteRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('blocking_type')) {
      context.handle(
        _blockingTypeMeta,
        blockingType.isAcceptableOrUnknown(
          data['blocking_type']!,
          _blockingTypeMeta,
        ),
      );
    }
    if (data.containsKey('is_anywhere_in_url')) {
      context.handle(
        _isAnywhereInUrlMeta,
        isAnywhereInUrl.isAcceptableOrUnknown(
          data['is_anywhere_in_url']!,
          _isAnywhereInUrlMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WebsiteRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WebsiteRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      blockingType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}blocking_type'],
      )!,
      isAnywhereInUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_anywhere_in_url'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $WebsiteRulesTable createAlias(String alias) {
    return $WebsiteRulesTable(attachedDatabase, alias);
  }
}

class WebsiteRule extends DataClass implements Insertable<WebsiteRule> {
  final int id;
  final int profileId;
  final String name;
  final int blockingType;
  final bool isAnywhereInUrl;
  final bool isEnabled;
  const WebsiteRule({
    required this.id,
    required this.profileId,
    required this.name,
    required this.blockingType,
    required this.isAnywhereInUrl,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['name'] = Variable<String>(name);
    map['blocking_type'] = Variable<int>(blockingType);
    map['is_anywhere_in_url'] = Variable<bool>(isAnywhereInUrl);
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  WebsiteRulesCompanion toCompanion(bool nullToAbsent) {
    return WebsiteRulesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      blockingType: Value(blockingType),
      isAnywhereInUrl: Value(isAnywhereInUrl),
      isEnabled: Value(isEnabled),
    );
  }

  factory WebsiteRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WebsiteRule(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      blockingType: serializer.fromJson<int>(json['blockingType']),
      isAnywhereInUrl: serializer.fromJson<bool>(json['isAnywhereInUrl']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'name': serializer.toJson<String>(name),
      'blockingType': serializer.toJson<int>(blockingType),
      'isAnywhereInUrl': serializer.toJson<bool>(isAnywhereInUrl),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  WebsiteRule copyWith({
    int? id,
    int? profileId,
    String? name,
    int? blockingType,
    bool? isAnywhereInUrl,
    bool? isEnabled,
  }) => WebsiteRule(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    blockingType: blockingType ?? this.blockingType,
    isAnywhereInUrl: isAnywhereInUrl ?? this.isAnywhereInUrl,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  WebsiteRule copyWithCompanion(WebsiteRulesCompanion data) {
    return WebsiteRule(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      blockingType: data.blockingType.present
          ? data.blockingType.value
          : this.blockingType,
      isAnywhereInUrl: data.isAnywhereInUrl.present
          ? data.isAnywhereInUrl.value
          : this.isAnywhereInUrl,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WebsiteRule(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('blockingType: $blockingType, ')
          ..write('isAnywhereInUrl: $isAnywhereInUrl, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    blockingType,
    isAnywhereInUrl,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WebsiteRule &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.blockingType == this.blockingType &&
          other.isAnywhereInUrl == this.isAnywhereInUrl &&
          other.isEnabled == this.isEnabled);
}

class WebsiteRulesCompanion extends UpdateCompanion<WebsiteRule> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> name;
  final Value<int> blockingType;
  final Value<bool> isAnywhereInUrl;
  final Value<bool> isEnabled;
  const WebsiteRulesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.blockingType = const Value.absent(),
    this.isAnywhereInUrl = const Value.absent(),
    this.isEnabled = const Value.absent(),
  });
  WebsiteRulesCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String name,
    this.blockingType = const Value.absent(),
    this.isAnywhereInUrl = const Value.absent(),
    this.isEnabled = const Value.absent(),
  }) : profileId = Value(profileId),
       name = Value(name);
  static Insertable<WebsiteRule> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? name,
    Expression<int>? blockingType,
    Expression<bool>? isAnywhereInUrl,
    Expression<bool>? isEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (blockingType != null) 'blocking_type': blockingType,
      if (isAnywhereInUrl != null) 'is_anywhere_in_url': isAnywhereInUrl,
      if (isEnabled != null) 'is_enabled': isEnabled,
    });
  }

  WebsiteRulesCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? name,
    Value<int>? blockingType,
    Value<bool>? isAnywhereInUrl,
    Value<bool>? isEnabled,
  }) {
    return WebsiteRulesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      blockingType: blockingType ?? this.blockingType,
      isAnywhereInUrl: isAnywhereInUrl ?? this.isAnywhereInUrl,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (blockingType.present) {
      map['blocking_type'] = Variable<int>(blockingType.value);
    }
    if (isAnywhereInUrl.present) {
      map['is_anywhere_in_url'] = Variable<bool>(isAnywhereInUrl.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WebsiteRulesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('blockingType: $blockingType, ')
          ..write('isAnywhereInUrl: $isAnywhereInUrl, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }
}

class $IntervalsTable extends Intervals
    with TableInfo<$IntervalsTable, Interval> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntervalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _fromMinutesMeta = const VerificationMeta(
    'fromMinutes',
  );
  @override
  late final GeneratedColumn<int> fromMinutes = GeneratedColumn<int>(
    'from_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toMinutesMeta = const VerificationMeta(
    'toMinutes',
  );
  @override
  late final GeneratedColumn<int> toMinutes = GeneratedColumn<int>(
    'to_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAllDayAutoMeta = const VerificationMeta(
    'isAllDayAuto',
  );
  @override
  late final GeneratedColumn<bool> isAllDayAuto = GeneratedColumn<bool>(
    'is_all_day_auto',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day_auto" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    fromMinutes,
    toMinutes,
    parentId,
    isAllDayAuto,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intervals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Interval> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('from_minutes')) {
      context.handle(
        _fromMinutesMeta,
        fromMinutes.isAcceptableOrUnknown(
          data['from_minutes']!,
          _fromMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromMinutesMeta);
    }
    if (data.containsKey('to_minutes')) {
      context.handle(
        _toMinutesMeta,
        toMinutes.isAcceptableOrUnknown(data['to_minutes']!, _toMinutesMeta),
      );
    } else if (isInserting) {
      context.missing(_toMinutesMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('is_all_day_auto')) {
      context.handle(
        _isAllDayAutoMeta,
        isAllDayAuto.isAcceptableOrUnknown(
          data['is_all_day_auto']!,
          _isAllDayAutoMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Interval map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Interval(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      fromMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_minutes'],
      )!,
      toMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_minutes'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      isAllDayAuto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day_auto'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $IntervalsTable createAlias(String alias) {
    return $IntervalsTable(attachedDatabase, alias);
  }
}

class Interval extends DataClass implements Insertable<Interval> {
  final int id;
  final int profileId;
  final int fromMinutes;
  final int toMinutes;
  final int? parentId;
  final bool isAllDayAuto;
  final bool isEnabled;
  const Interval({
    required this.id,
    required this.profileId,
    required this.fromMinutes,
    required this.toMinutes,
    this.parentId,
    required this.isAllDayAuto,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['from_minutes'] = Variable<int>(fromMinutes);
    map['to_minutes'] = Variable<int>(toMinutes);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['is_all_day_auto'] = Variable<bool>(isAllDayAuto);
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  IntervalsCompanion toCompanion(bool nullToAbsent) {
    return IntervalsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      fromMinutes: Value(fromMinutes),
      toMinutes: Value(toMinutes),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      isAllDayAuto: Value(isAllDayAuto),
      isEnabled: Value(isEnabled),
    );
  }

  factory Interval.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Interval(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      fromMinutes: serializer.fromJson<int>(json['fromMinutes']),
      toMinutes: serializer.fromJson<int>(json['toMinutes']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      isAllDayAuto: serializer.fromJson<bool>(json['isAllDayAuto']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'fromMinutes': serializer.toJson<int>(fromMinutes),
      'toMinutes': serializer.toJson<int>(toMinutes),
      'parentId': serializer.toJson<int?>(parentId),
      'isAllDayAuto': serializer.toJson<bool>(isAllDayAuto),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  Interval copyWith({
    int? id,
    int? profileId,
    int? fromMinutes,
    int? toMinutes,
    Value<int?> parentId = const Value.absent(),
    bool? isAllDayAuto,
    bool? isEnabled,
  }) => Interval(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    fromMinutes: fromMinutes ?? this.fromMinutes,
    toMinutes: toMinutes ?? this.toMinutes,
    parentId: parentId.present ? parentId.value : this.parentId,
    isAllDayAuto: isAllDayAuto ?? this.isAllDayAuto,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  Interval copyWithCompanion(IntervalsCompanion data) {
    return Interval(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      fromMinutes: data.fromMinutes.present
          ? data.fromMinutes.value
          : this.fromMinutes,
      toMinutes: data.toMinutes.present ? data.toMinutes.value : this.toMinutes,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      isAllDayAuto: data.isAllDayAuto.present
          ? data.isAllDayAuto.value
          : this.isAllDayAuto,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Interval(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('fromMinutes: $fromMinutes, ')
          ..write('toMinutes: $toMinutes, ')
          ..write('parentId: $parentId, ')
          ..write('isAllDayAuto: $isAllDayAuto, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    fromMinutes,
    toMinutes,
    parentId,
    isAllDayAuto,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Interval &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.fromMinutes == this.fromMinutes &&
          other.toMinutes == this.toMinutes &&
          other.parentId == this.parentId &&
          other.isAllDayAuto == this.isAllDayAuto &&
          other.isEnabled == this.isEnabled);
}

class IntervalsCompanion extends UpdateCompanion<Interval> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<int> fromMinutes;
  final Value<int> toMinutes;
  final Value<int?> parentId;
  final Value<bool> isAllDayAuto;
  final Value<bool> isEnabled;
  const IntervalsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.fromMinutes = const Value.absent(),
    this.toMinutes = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isAllDayAuto = const Value.absent(),
    this.isEnabled = const Value.absent(),
  });
  IntervalsCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required int fromMinutes,
    required int toMinutes,
    this.parentId = const Value.absent(),
    this.isAllDayAuto = const Value.absent(),
    this.isEnabled = const Value.absent(),
  }) : profileId = Value(profileId),
       fromMinutes = Value(fromMinutes),
       toMinutes = Value(toMinutes);
  static Insertable<Interval> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<int>? fromMinutes,
    Expression<int>? toMinutes,
    Expression<int>? parentId,
    Expression<bool>? isAllDayAuto,
    Expression<bool>? isEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (fromMinutes != null) 'from_minutes': fromMinutes,
      if (toMinutes != null) 'to_minutes': toMinutes,
      if (parentId != null) 'parent_id': parentId,
      if (isAllDayAuto != null) 'is_all_day_auto': isAllDayAuto,
      if (isEnabled != null) 'is_enabled': isEnabled,
    });
  }

  IntervalsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<int>? fromMinutes,
    Value<int>? toMinutes,
    Value<int?>? parentId,
    Value<bool>? isAllDayAuto,
    Value<bool>? isEnabled,
  }) {
    return IntervalsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      fromMinutes: fromMinutes ?? this.fromMinutes,
      toMinutes: toMinutes ?? this.toMinutes,
      parentId: parentId ?? this.parentId,
      isAllDayAuto: isAllDayAuto ?? this.isAllDayAuto,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (fromMinutes.present) {
      map['from_minutes'] = Variable<int>(fromMinutes.value);
    }
    if (toMinutes.present) {
      map['to_minutes'] = Variable<int>(toMinutes.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (isAllDayAuto.present) {
      map['is_all_day_auto'] = Variable<bool>(isAllDayAuto.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntervalsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('fromMinutes: $fromMinutes, ')
          ..write('toMinutes: $toMinutes, ')
          ..write('parentId: $parentId, ')
          ..write('isAllDayAuto: $isAllDayAuto, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }
}

class $WifiNetworksTable extends WifiNetworks
    with TableInfo<$WifiNetworksTable, WifiNetwork> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WifiNetworksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _ssidMeta = const VerificationMeta('ssid');
  @override
  late final GeneratedColumn<String> ssid = GeneratedColumn<String>(
    'ssid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, profileId, ssid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wifi_networks';
  @override
  VerificationContext validateIntegrity(
    Insertable<WifiNetwork> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('ssid')) {
      context.handle(
        _ssidMeta,
        ssid.isAcceptableOrUnknown(data['ssid']!, _ssidMeta),
      );
    } else if (isInserting) {
      context.missing(_ssidMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WifiNetwork map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WifiNetwork(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      ssid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ssid'],
      )!,
    );
  }

  @override
  $WifiNetworksTable createAlias(String alias) {
    return $WifiNetworksTable(attachedDatabase, alias);
  }
}

class WifiNetwork extends DataClass implements Insertable<WifiNetwork> {
  final int id;
  final int profileId;
  final String ssid;
  const WifiNetwork({
    required this.id,
    required this.profileId,
    required this.ssid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    map['ssid'] = Variable<String>(ssid);
    return map;
  }

  WifiNetworksCompanion toCompanion(bool nullToAbsent) {
    return WifiNetworksCompanion(
      id: Value(id),
      profileId: Value(profileId),
      ssid: Value(ssid),
    );
  }

  factory WifiNetwork.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WifiNetwork(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      ssid: serializer.fromJson<String>(json['ssid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'ssid': serializer.toJson<String>(ssid),
    };
  }

  WifiNetwork copyWith({int? id, int? profileId, String? ssid}) => WifiNetwork(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    ssid: ssid ?? this.ssid,
  );
  WifiNetwork copyWithCompanion(WifiNetworksCompanion data) {
    return WifiNetwork(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      ssid: data.ssid.present ? data.ssid.value : this.ssid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WifiNetwork(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('ssid: $ssid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, profileId, ssid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WifiNetwork &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.ssid == this.ssid);
}

class WifiNetworksCompanion extends UpdateCompanion<WifiNetwork> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<String> ssid;
  const WifiNetworksCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.ssid = const Value.absent(),
  });
  WifiNetworksCompanion.insert({
    this.id = const Value.absent(),
    required int profileId,
    required String ssid,
  }) : profileId = Value(profileId),
       ssid = Value(ssid);
  static Insertable<WifiNetwork> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<String>? ssid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (ssid != null) 'ssid': ssid,
    });
  }

  WifiNetworksCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<String>? ssid,
  }) {
    return WifiNetworksCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      ssid: ssid ?? this.ssid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (ssid.present) {
      map['ssid'] = Variable<String>(ssid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WifiNetworksCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('ssid: $ssid')
          ..write(')'))
        .toString();
  }
}

class $RestrictedAccessEventsTable extends RestrictedAccessEvents
    with TableInfo<$RestrictedAccessEventsTable, RestrictedAccessEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestrictedAccessEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayStartDateMeta = const VerificationMeta(
    'dayStartDate',
  );
  @override
  late final GeneratedColumn<String> dayStartDate = GeneratedColumn<String>(
    'day_start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<int> eventType = GeneratedColumn<int>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restrictionTypeMeta = const VerificationMeta(
    'restrictionType',
  );
  @override
  late final GeneratedColumn<int> restrictionType = GeneratedColumn<int>(
    'restriction_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAt,
    dayStartDate,
    packageName,
    eventType,
    restrictionType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restricted_access_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestrictedAccessEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('day_start_date')) {
      context.handle(
        _dayStartDateMeta,
        dayStartDate.isAcceptableOrUnknown(
          data['day_start_date']!,
          _dayStartDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayStartDateMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('restriction_type')) {
      context.handle(
        _restrictionTypeMeta,
        restrictionType.isAcceptableOrUnknown(
          data['restriction_type']!,
          _restrictionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restrictionTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RestrictedAccessEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestrictedAccessEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      dayStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_start_date'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_type'],
      )!,
      restrictionType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}restriction_type'],
      )!,
    );
  }

  @override
  $RestrictedAccessEventsTable createAlias(String alias) {
    return $RestrictedAccessEventsTable(attachedDatabase, alias);
  }
}

class RestrictedAccessEvent extends DataClass
    implements Insertable<RestrictedAccessEvent> {
  final int id;
  final int occurredAt;
  final String dayStartDate;
  final String packageName;
  final int eventType;
  final int restrictionType;
  const RestrictedAccessEvent({
    required this.id,
    required this.occurredAt,
    required this.dayStartDate,
    required this.packageName,
    required this.eventType,
    required this.restrictionType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['day_start_date'] = Variable<String>(dayStartDate);
    map['package_name'] = Variable<String>(packageName);
    map['event_type'] = Variable<int>(eventType);
    map['restriction_type'] = Variable<int>(restrictionType);
    return map;
  }

  RestrictedAccessEventsCompanion toCompanion(bool nullToAbsent) {
    return RestrictedAccessEventsCompanion(
      id: Value(id),
      occurredAt: Value(occurredAt),
      dayStartDate: Value(dayStartDate),
      packageName: Value(packageName),
      eventType: Value(eventType),
      restrictionType: Value(restrictionType),
    );
  }

  factory RestrictedAccessEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestrictedAccessEvent(
      id: serializer.fromJson<int>(json['id']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      dayStartDate: serializer.fromJson<String>(json['dayStartDate']),
      packageName: serializer.fromJson<String>(json['packageName']),
      eventType: serializer.fromJson<int>(json['eventType']),
      restrictionType: serializer.fromJson<int>(json['restrictionType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'dayStartDate': serializer.toJson<String>(dayStartDate),
      'packageName': serializer.toJson<String>(packageName),
      'eventType': serializer.toJson<int>(eventType),
      'restrictionType': serializer.toJson<int>(restrictionType),
    };
  }

  RestrictedAccessEvent copyWith({
    int? id,
    int? occurredAt,
    String? dayStartDate,
    String? packageName,
    int? eventType,
    int? restrictionType,
  }) => RestrictedAccessEvent(
    id: id ?? this.id,
    occurredAt: occurredAt ?? this.occurredAt,
    dayStartDate: dayStartDate ?? this.dayStartDate,
    packageName: packageName ?? this.packageName,
    eventType: eventType ?? this.eventType,
    restrictionType: restrictionType ?? this.restrictionType,
  );
  RestrictedAccessEvent copyWithCompanion(
    RestrictedAccessEventsCompanion data,
  ) {
    return RestrictedAccessEvent(
      id: data.id.present ? data.id.value : this.id,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      dayStartDate: data.dayStartDate.present
          ? data.dayStartDate.value
          : this.dayStartDate,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      restrictionType: data.restrictionType.present
          ? data.restrictionType.value
          : this.restrictionType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestrictedAccessEvent(')
          ..write('id: $id, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dayStartDate: $dayStartDate, ')
          ..write('packageName: $packageName, ')
          ..write('eventType: $eventType, ')
          ..write('restrictionType: $restrictionType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAt,
    dayStartDate,
    packageName,
    eventType,
    restrictionType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestrictedAccessEvent &&
          other.id == this.id &&
          other.occurredAt == this.occurredAt &&
          other.dayStartDate == this.dayStartDate &&
          other.packageName == this.packageName &&
          other.eventType == this.eventType &&
          other.restrictionType == this.restrictionType);
}

class RestrictedAccessEventsCompanion
    extends UpdateCompanion<RestrictedAccessEvent> {
  final Value<int> id;
  final Value<int> occurredAt;
  final Value<String> dayStartDate;
  final Value<String> packageName;
  final Value<int> eventType;
  final Value<int> restrictionType;
  const RestrictedAccessEventsCompanion({
    this.id = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.dayStartDate = const Value.absent(),
    this.packageName = const Value.absent(),
    this.eventType = const Value.absent(),
    this.restrictionType = const Value.absent(),
  });
  RestrictedAccessEventsCompanion.insert({
    this.id = const Value.absent(),
    required int occurredAt,
    required String dayStartDate,
    required String packageName,
    required int eventType,
    required int restrictionType,
  }) : occurredAt = Value(occurredAt),
       dayStartDate = Value(dayStartDate),
       packageName = Value(packageName),
       eventType = Value(eventType),
       restrictionType = Value(restrictionType);
  static Insertable<RestrictedAccessEvent> custom({
    Expression<int>? id,
    Expression<int>? occurredAt,
    Expression<String>? dayStartDate,
    Expression<String>? packageName,
    Expression<int>? eventType,
    Expression<int>? restrictionType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (dayStartDate != null) 'day_start_date': dayStartDate,
      if (packageName != null) 'package_name': packageName,
      if (eventType != null) 'event_type': eventType,
      if (restrictionType != null) 'restriction_type': restrictionType,
    });
  }

  RestrictedAccessEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? occurredAt,
    Value<String>? dayStartDate,
    Value<String>? packageName,
    Value<int>? eventType,
    Value<int>? restrictionType,
  }) {
    return RestrictedAccessEventsCompanion(
      id: id ?? this.id,
      occurredAt: occurredAt ?? this.occurredAt,
      dayStartDate: dayStartDate ?? this.dayStartDate,
      packageName: packageName ?? this.packageName,
      eventType: eventType ?? this.eventType,
      restrictionType: restrictionType ?? this.restrictionType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (dayStartDate.present) {
      map['day_start_date'] = Variable<String>(dayStartDate.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<int>(eventType.value);
    }
    if (restrictionType.present) {
      map['restriction_type'] = Variable<int>(restrictionType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestrictedAccessEventsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('dayStartDate: $dayStartDate, ')
          ..write('packageName: $packageName, ')
          ..write('eventType: $eventType, ')
          ..write('restrictionType: $restrictionType')
          ..write(')'))
        .toString();
  }
}

class $LauncherFoldersTable extends LauncherFolders
    with TableInfo<$LauncherFoldersTable, LauncherFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LauncherFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, orderIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'launcher_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LauncherFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LauncherFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LauncherFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $LauncherFoldersTable createAlias(String alias) {
    return $LauncherFoldersTable(attachedDatabase, alias);
  }
}

class LauncherFolder extends DataClass implements Insertable<LauncherFolder> {
  final int id;
  final String name;
  final int orderIndex;
  const LauncherFolder({
    required this.id,
    required this.name,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  LauncherFoldersCompanion toCompanion(bool nullToAbsent) {
    return LauncherFoldersCompanion(
      id: Value(id),
      name: Value(name),
      orderIndex: Value(orderIndex),
    );
  }

  factory LauncherFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LauncherFolder(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  LauncherFolder copyWith({int? id, String? name, int? orderIndex}) =>
      LauncherFolder(
        id: id ?? this.id,
        name: name ?? this.name,
        orderIndex: orderIndex ?? this.orderIndex,
      );
  LauncherFolder copyWithCompanion(LauncherFoldersCompanion data) {
    return LauncherFolder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LauncherFolder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LauncherFolder &&
          other.id == this.id &&
          other.name == this.name &&
          other.orderIndex == this.orderIndex);
}

class LauncherFoldersCompanion extends UpdateCompanion<LauncherFolder> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> orderIndex;
  const LauncherFoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  LauncherFoldersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int orderIndex,
  }) : name = Value(name),
       orderIndex = Value(orderIndex);
  static Insertable<LauncherFolder> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  LauncherFoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? orderIndex,
  }) {
    return LauncherFoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LauncherFoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES applications (package_name) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES launcher_folders (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, packageName, orderIndex, folderId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packageName},
  ];
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final int id;
  final String packageName;
  final int orderIndex;

  /// Cartella di appartenenza nella home del launcher.
  ///
  /// - `null` → preferito "sciolto": `orderIndex` vive nello spazio top-level
  ///   (condiviso con le [LauncherFolders]).
  /// - valorizzato → preferito dentro la cartella: `orderIndex` è relativo agli
  ///   altri preferiti della stessa cartella.
  ///
  /// `onDelete: setNull` → eliminando una cartella i suoi preferiti tornano
  /// sciolti nella home invece di sparire (la rimozione cartella non deve mai
  /// cancellare app preferite).
  final int? folderId;
  const Favorite({
    required this.id,
    required this.packageName,
    required this.orderIndex,
    this.folderId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['package_name'] = Variable<String>(packageName);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      id: Value(id),
      packageName: Value(packageName),
      orderIndex: Value(orderIndex),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      id: serializer.fromJson<int>(json['id']),
      packageName: serializer.fromJson<String>(json['packageName']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      folderId: serializer.fromJson<int?>(json['folderId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packageName': serializer.toJson<String>(packageName),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'folderId': serializer.toJson<int?>(folderId),
    };
  }

  Favorite copyWith({
    int? id,
    String? packageName,
    int? orderIndex,
    Value<int?> folderId = const Value.absent(),
  }) => Favorite(
    id: id ?? this.id,
    packageName: packageName ?? this.packageName,
    orderIndex: orderIndex ?? this.orderIndex,
    folderId: folderId.present ? folderId.value : this.folderId,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      id: data.id.present ? data.id.value : this.id,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('folderId: $folderId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, packageName, orderIndex, folderId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.id == this.id &&
          other.packageName == this.packageName &&
          other.orderIndex == this.orderIndex &&
          other.folderId == this.folderId);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<int> id;
  final Value<String> packageName;
  final Value<int> orderIndex;
  final Value<int?> folderId;
  const FavoritesCompanion({
    this.id = const Value.absent(),
    this.packageName = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.folderId = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.id = const Value.absent(),
    required String packageName,
    required int orderIndex,
    this.folderId = const Value.absent(),
  }) : packageName = Value(packageName),
       orderIndex = Value(orderIndex);
  static Insertable<Favorite> custom({
    Expression<int>? id,
    Expression<String>? packageName,
    Expression<int>? orderIndex,
    Expression<int>? folderId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageName != null) 'package_name': packageName,
      if (orderIndex != null) 'order_index': orderIndex,
      if (folderId != null) 'folder_id': folderId,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? id,
    Value<String>? packageName,
    Value<int>? orderIndex,
    Value<int?>? folderId,
  }) {
    return FavoritesCompanion(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      orderIndex: orderIndex ?? this.orderIndex,
      folderId: folderId ?? this.folderId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('folderId: $folderId')
          ..write(')'))
        .toString();
  }
}

class $AchievementsUnlockedTable extends AchievementsUnlocked
    with TableInfo<$AchievementsUnlockedTable, AchievementsUnlockedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsUnlockedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements_unlocked';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementsUnlockedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AchievementsUnlockedData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementsUnlockedData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      )!,
    );
  }

  @override
  $AchievementsUnlockedTable createAlias(String alias) {
    return $AchievementsUnlockedTable(attachedDatabase, alias);
  }
}

class AchievementsUnlockedData extends DataClass
    implements Insertable<AchievementsUnlockedData> {
  final String id;
  final int unlockedAt;
  const AchievementsUnlockedData({required this.id, required this.unlockedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unlocked_at'] = Variable<int>(unlockedAt);
    return map;
  }

  AchievementsUnlockedCompanion toCompanion(bool nullToAbsent) {
    return AchievementsUnlockedCompanion(
      id: Value(id),
      unlockedAt: Value(unlockedAt),
    );
  }

  factory AchievementsUnlockedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementsUnlockedData(
      id: serializer.fromJson<String>(json['id']),
      unlockedAt: serializer.fromJson<int>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unlockedAt': serializer.toJson<int>(unlockedAt),
    };
  }

  AchievementsUnlockedData copyWith({String? id, int? unlockedAt}) =>
      AchievementsUnlockedData(
        id: id ?? this.id,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );
  AchievementsUnlockedData copyWithCompanion(
    AchievementsUnlockedCompanion data,
  ) {
    return AchievementsUnlockedData(
      id: data.id.present ? data.id.value : this.id,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsUnlockedData(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementsUnlockedData &&
          other.id == this.id &&
          other.unlockedAt == this.unlockedAt);
}

class AchievementsUnlockedCompanion
    extends UpdateCompanion<AchievementsUnlockedData> {
  final Value<String> id;
  final Value<int> unlockedAt;
  final Value<int> rowid;
  const AchievementsUnlockedCompanion({
    this.id = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsUnlockedCompanion.insert({
    required String id,
    required int unlockedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unlockedAt = Value(unlockedAt);
  static Insertable<AchievementsUnlockedData> custom({
    Expression<String>? id,
    Expression<int>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsUnlockedCompanion copyWith({
    Value<String>? id,
    Value<int>? unlockedAt,
    Value<int>? rowid,
  }) {
    return AchievementsUnlockedCompanion(
      id: id ?? this.id,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsUnlockedCompanion(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $ApplicationsTable applications = $ApplicationsTable(this);
  late final $AppProfileRelationsTable appProfileRelations =
      $AppProfileRelationsTable(this);
  late final $WebsiteRulesTable websiteRules = $WebsiteRulesTable(this);
  late final $IntervalsTable intervals = $IntervalsTable(this);
  late final $WifiNetworksTable wifiNetworks = $WifiNetworksTable(this);
  late final $RestrictedAccessEventsTable restrictedAccessEvents =
      $RestrictedAccessEventsTable(this);
  late final $LauncherFoldersTable launcherFolders = $LauncherFoldersTable(
    this,
  );
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $AchievementsUnlockedTable achievementsUnlocked =
      $AchievementsUnlockedTable(this);
  late final RestrictedAccessEventsDao restrictedAccessEventsDao =
      RestrictedAccessEventsDao(this as AppDatabase);
  late final AchievementsDao achievementsDao = AchievementsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    applications,
    appProfileRelations,
    websiteRules,
    intervals,
    wifiNetworks,
    restrictedAccessEvents,
    launcherFolders,
    favorites,
    achievementsUnlocked,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'applications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'launcher_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> typeCombinations,
      Value<int> onConditions,
      Value<int> operator,
      Value<int> dayFlags,
      Value<bool> blockNotifications,
      Value<bool> blockLaunch,
      Value<bool> addNewApplications,
      Value<bool> isEnabled,
      Value<bool> isLocked,
      Value<int> lastStartTime,
      Value<int> onUntil,
      Value<int> lockedUntil,
      Value<int> lockAt,
      Value<int> pausedUntil,
      Value<int> blockingMode,
      Value<String> emoji,
      Value<bool> blockUnsupportedBrowsers,
      Value<bool> blockAdultContent,
      Value<int> sortOrder,
      Value<String> colorHex,
      Value<int?> presetId,
      Value<int> skipAllowance,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> typeCombinations,
      Value<int> onConditions,
      Value<int> operator,
      Value<int> dayFlags,
      Value<bool> blockNotifications,
      Value<bool> blockLaunch,
      Value<bool> addNewApplications,
      Value<bool> isEnabled,
      Value<bool> isLocked,
      Value<int> lastStartTime,
      Value<int> onUntil,
      Value<int> lockedUntil,
      Value<int> lockAt,
      Value<int> pausedUntil,
      Value<int> blockingMode,
      Value<String> emoji,
      Value<bool> blockUnsupportedBrowsers,
      Value<bool> blockAdultContent,
      Value<int> sortOrder,
      Value<String> colorHex,
      Value<int?> presetId,
      Value<int> skipAllowance,
    });

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $AppProfileRelationsTable,
    List<AppProfileRelation>
  >
  _appProfileRelationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.appProfileRelations,
        aliasName: $_aliasNameGenerator(
          db.profiles.id,
          db.appProfileRelations.profileId,
        ),
      );

  $$AppProfileRelationsTableProcessedTableManager get appProfileRelationsRefs {
    final manager = $$AppProfileRelationsTableTableManager(
      $_db,
      $_db.appProfileRelations,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _appProfileRelationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WebsiteRulesTable, List<WebsiteRule>>
  _websiteRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.websiteRules,
    aliasName: $_aliasNameGenerator(db.profiles.id, db.websiteRules.profileId),
  );

  $$WebsiteRulesTableProcessedTableManager get websiteRulesRefs {
    final manager = $$WebsiteRulesTableTableManager(
      $_db,
      $_db.websiteRules,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_websiteRulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IntervalsTable, List<Interval>>
  _intervalsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.intervals,
    aliasName: $_aliasNameGenerator(db.profiles.id, db.intervals.profileId),
  );

  $$IntervalsTableProcessedTableManager get intervalsRefs {
    final manager = $$IntervalsTableTableManager(
      $_db,
      $_db.intervals,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_intervalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WifiNetworksTable, List<WifiNetwork>>
  _wifiNetworksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wifiNetworks,
    aliasName: $_aliasNameGenerator(db.profiles.id, db.wifiNetworks.profileId),
  );

  $$WifiNetworksTableProcessedTableManager get wifiNetworksRefs {
    final manager = $$WifiNetworksTableTableManager(
      $_db,
      $_db.wifiNetworks,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wifiNetworksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typeCombinations => $composableBuilder(
    column: $table.typeCombinations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onConditions => $composableBuilder(
    column: $table.onConditions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get operator => $composableBuilder(
    column: $table.operator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayFlags => $composableBuilder(
    column: $table.dayFlags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blockNotifications => $composableBuilder(
    column: $table.blockNotifications,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blockLaunch => $composableBuilder(
    column: $table.blockLaunch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get addNewApplications => $composableBuilder(
    column: $table.addNewApplications,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastStartTime => $composableBuilder(
    column: $table.lastStartTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onUntil => $composableBuilder(
    column: $table.onUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockAt => $composableBuilder(
    column: $table.lockAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockingMode => $composableBuilder(
    column: $table.blockingMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blockUnsupportedBrowsers => $composableBuilder(
    column: $table.blockUnsupportedBrowsers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blockAdultContent => $composableBuilder(
    column: $table.blockAdultContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get presetId => $composableBuilder(
    column: $table.presetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skipAllowance => $composableBuilder(
    column: $table.skipAllowance,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> appProfileRelationsRefs(
    Expression<bool> Function($$AppProfileRelationsTableFilterComposer f) f,
  ) {
    final $$AppProfileRelationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appProfileRelations,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppProfileRelationsTableFilterComposer(
            $db: $db,
            $table: $db.appProfileRelations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> websiteRulesRefs(
    Expression<bool> Function($$WebsiteRulesTableFilterComposer f) f,
  ) {
    final $$WebsiteRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.websiteRules,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WebsiteRulesTableFilterComposer(
            $db: $db,
            $table: $db.websiteRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> intervalsRefs(
    Expression<bool> Function($$IntervalsTableFilterComposer f) f,
  ) {
    final $$IntervalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intervals,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntervalsTableFilterComposer(
            $db: $db,
            $table: $db.intervals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wifiNetworksRefs(
    Expression<bool> Function($$WifiNetworksTableFilterComposer f) f,
  ) {
    final $$WifiNetworksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wifiNetworks,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WifiNetworksTableFilterComposer(
            $db: $db,
            $table: $db.wifiNetworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typeCombinations => $composableBuilder(
    column: $table.typeCombinations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onConditions => $composableBuilder(
    column: $table.onConditions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operator => $composableBuilder(
    column: $table.operator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayFlags => $composableBuilder(
    column: $table.dayFlags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blockNotifications => $composableBuilder(
    column: $table.blockNotifications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blockLaunch => $composableBuilder(
    column: $table.blockLaunch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get addNewApplications => $composableBuilder(
    column: $table.addNewApplications,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastStartTime => $composableBuilder(
    column: $table.lastStartTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onUntil => $composableBuilder(
    column: $table.onUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockAt => $composableBuilder(
    column: $table.lockAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockingMode => $composableBuilder(
    column: $table.blockingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blockUnsupportedBrowsers => $composableBuilder(
    column: $table.blockUnsupportedBrowsers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blockAdultContent => $composableBuilder(
    column: $table.blockAdultContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get presetId => $composableBuilder(
    column: $table.presetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skipAllowance => $composableBuilder(
    column: $table.skipAllowance,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get typeCombinations => $composableBuilder(
    column: $table.typeCombinations,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onConditions => $composableBuilder(
    column: $table.onConditions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get operator =>
      $composableBuilder(column: $table.operator, builder: (column) => column);

  GeneratedColumn<int> get dayFlags =>
      $composableBuilder(column: $table.dayFlags, builder: (column) => column);

  GeneratedColumn<bool> get blockNotifications => $composableBuilder(
    column: $table.blockNotifications,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blockLaunch => $composableBuilder(
    column: $table.blockLaunch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get addNewApplications => $composableBuilder(
    column: $table.addNewApplications,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<int> get lastStartTime => $composableBuilder(
    column: $table.lastStartTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onUntil =>
      $composableBuilder(column: $table.onUntil, builder: (column) => column);

  GeneratedColumn<int> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lockAt =>
      $composableBuilder(column: $table.lockAt, builder: (column) => column);

  GeneratedColumn<int> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get blockingMode => $composableBuilder(
    column: $table.blockingMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<bool> get blockUnsupportedBrowsers => $composableBuilder(
    column: $table.blockUnsupportedBrowsers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blockAdultContent => $composableBuilder(
    column: $table.blockAdultContent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<int> get presetId =>
      $composableBuilder(column: $table.presetId, builder: (column) => column);

  GeneratedColumn<int> get skipAllowance => $composableBuilder(
    column: $table.skipAllowance,
    builder: (column) => column,
  );

  Expression<T> appProfileRelationsRefs<T extends Object>(
    Expression<T> Function($$AppProfileRelationsTableAnnotationComposer a) f,
  ) {
    final $$AppProfileRelationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.appProfileRelations,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AppProfileRelationsTableAnnotationComposer(
                $db: $db,
                $table: $db.appProfileRelations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> websiteRulesRefs<T extends Object>(
    Expression<T> Function($$WebsiteRulesTableAnnotationComposer a) f,
  ) {
    final $$WebsiteRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.websiteRules,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WebsiteRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.websiteRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> intervalsRefs<T extends Object>(
    Expression<T> Function($$IntervalsTableAnnotationComposer a) f,
  ) {
    final $$IntervalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.intervals,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IntervalsTableAnnotationComposer(
            $db: $db,
            $table: $db.intervals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wifiNetworksRefs<T extends Object>(
    Expression<T> Function($$WifiNetworksTableAnnotationComposer a) f,
  ) {
    final $$WifiNetworksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wifiNetworks,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WifiNetworksTableAnnotationComposer(
            $db: $db,
            $table: $db.wifiNetworks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({
            bool appProfileRelationsRefs,
            bool websiteRulesRefs,
            bool intervalsRefs,
            bool wifiNetworksRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> typeCombinations = const Value.absent(),
                Value<int> onConditions = const Value.absent(),
                Value<int> operator = const Value.absent(),
                Value<int> dayFlags = const Value.absent(),
                Value<bool> blockNotifications = const Value.absent(),
                Value<bool> blockLaunch = const Value.absent(),
                Value<bool> addNewApplications = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<int> lastStartTime = const Value.absent(),
                Value<int> onUntil = const Value.absent(),
                Value<int> lockedUntil = const Value.absent(),
                Value<int> lockAt = const Value.absent(),
                Value<int> pausedUntil = const Value.absent(),
                Value<int> blockingMode = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<bool> blockUnsupportedBrowsers = const Value.absent(),
                Value<bool> blockAdultContent = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<int?> presetId = const Value.absent(),
                Value<int> skipAllowance = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                title: title,
                typeCombinations: typeCombinations,
                onConditions: onConditions,
                operator: operator,
                dayFlags: dayFlags,
                blockNotifications: blockNotifications,
                blockLaunch: blockLaunch,
                addNewApplications: addNewApplications,
                isEnabled: isEnabled,
                isLocked: isLocked,
                lastStartTime: lastStartTime,
                onUntil: onUntil,
                lockedUntil: lockedUntil,
                lockAt: lockAt,
                pausedUntil: pausedUntil,
                blockingMode: blockingMode,
                emoji: emoji,
                blockUnsupportedBrowsers: blockUnsupportedBrowsers,
                blockAdultContent: blockAdultContent,
                sortOrder: sortOrder,
                colorHex: colorHex,
                presetId: presetId,
                skipAllowance: skipAllowance,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> typeCombinations = const Value.absent(),
                Value<int> onConditions = const Value.absent(),
                Value<int> operator = const Value.absent(),
                Value<int> dayFlags = const Value.absent(),
                Value<bool> blockNotifications = const Value.absent(),
                Value<bool> blockLaunch = const Value.absent(),
                Value<bool> addNewApplications = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<int> lastStartTime = const Value.absent(),
                Value<int> onUntil = const Value.absent(),
                Value<int> lockedUntil = const Value.absent(),
                Value<int> lockAt = const Value.absent(),
                Value<int> pausedUntil = const Value.absent(),
                Value<int> blockingMode = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<bool> blockUnsupportedBrowsers = const Value.absent(),
                Value<bool> blockAdultContent = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<int?> presetId = const Value.absent(),
                Value<int> skipAllowance = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                title: title,
                typeCombinations: typeCombinations,
                onConditions: onConditions,
                operator: operator,
                dayFlags: dayFlags,
                blockNotifications: blockNotifications,
                blockLaunch: blockLaunch,
                addNewApplications: addNewApplications,
                isEnabled: isEnabled,
                isLocked: isLocked,
                lastStartTime: lastStartTime,
                onUntil: onUntil,
                lockedUntil: lockedUntil,
                lockAt: lockAt,
                pausedUntil: pausedUntil,
                blockingMode: blockingMode,
                emoji: emoji,
                blockUnsupportedBrowsers: blockUnsupportedBrowsers,
                blockAdultContent: blockAdultContent,
                sortOrder: sortOrder,
                colorHex: colorHex,
                presetId: presetId,
                skipAllowance: skipAllowance,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                appProfileRelationsRefs = false,
                websiteRulesRefs = false,
                intervalsRefs = false,
                wifiNetworksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (appProfileRelationsRefs) db.appProfileRelations,
                    if (websiteRulesRefs) db.websiteRules,
                    if (intervalsRefs) db.intervals,
                    if (wifiNetworksRefs) db.wifiNetworks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (appProfileRelationsRefs)
                        await $_getPrefetchedData<
                          Profile,
                          $ProfilesTable,
                          AppProfileRelation
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._appProfileRelationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).appProfileRelationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.profileId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (websiteRulesRefs)
                        await $_getPrefetchedData<
                          Profile,
                          $ProfilesTable,
                          WebsiteRule
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._websiteRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).websiteRulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.profileId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (intervalsRefs)
                        await $_getPrefetchedData<
                          Profile,
                          $ProfilesTable,
                          Interval
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._intervalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).intervalsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.profileId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (wifiNetworksRefs)
                        await $_getPrefetchedData<
                          Profile,
                          $ProfilesTable,
                          WifiNetwork
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._wifiNetworksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).wifiNetworksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.profileId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({
        bool appProfileRelationsRefs,
        bool websiteRulesRefs,
        bool intervalsRefs,
        bool wifiNetworksRefs,
      })
    >;
typedef $$ApplicationsTableCreateCompanionBuilder =
    ApplicationsCompanion Function({
      required String packageName,
      required String label,
      required String labelForSearch,
      Value<bool> isUninstalled,
      Value<int> rowid,
    });
typedef $$ApplicationsTableUpdateCompanionBuilder =
    ApplicationsCompanion Function({
      Value<String> packageName,
      Value<String> label,
      Value<String> labelForSearch,
      Value<bool> isUninstalled,
      Value<int> rowid,
    });

final class $$ApplicationsTableReferences
    extends BaseReferences<_$AppDatabase, $ApplicationsTable, Application> {
  $$ApplicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FavoritesTable, List<Favorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: $_aliasNameGenerator(
      db.applications.packageName,
      db.favorites.packageName,
    ),
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager($_db, $_db.favorites).filter(
      (f) => f.packageName.packageName.sqlEquals(
        $_itemColumn<String>('package_name')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ApplicationsTableFilterComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelForSearch => $composableBuilder(
    column: $table.labelForSearch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUninstalled => $composableBuilder(
    column: $table.isUninstalled,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageName,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.packageName,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelForSearch => $composableBuilder(
    column: $table.labelForSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUninstalled => $composableBuilder(
    column: $table.isUninstalled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ApplicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ApplicationsTable> {
  $$ApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get labelForSearch => $composableBuilder(
    column: $table.labelForSearch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUninstalled => $composableBuilder(
    column: $table.isUninstalled,
    builder: (column) => column,
  );

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageName,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.packageName,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ApplicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ApplicationsTable,
          Application,
          $$ApplicationsTableFilterComposer,
          $$ApplicationsTableOrderingComposer,
          $$ApplicationsTableAnnotationComposer,
          $$ApplicationsTableCreateCompanionBuilder,
          $$ApplicationsTableUpdateCompanionBuilder,
          (Application, $$ApplicationsTableReferences),
          Application,
          PrefetchHooks Function({bool favoritesRefs})
        > {
  $$ApplicationsTableTableManager(_$AppDatabase db, $ApplicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ApplicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageName = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> labelForSearch = const Value.absent(),
                Value<bool> isUninstalled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApplicationsCompanion(
                packageName: packageName,
                label: label,
                labelForSearch: labelForSearch,
                isUninstalled: isUninstalled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageName,
                required String label,
                required String labelForSearch,
                Value<bool> isUninstalled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ApplicationsCompanion.insert(
                packageName: packageName,
                label: label,
                labelForSearch: labelForSearch,
                isUninstalled: isUninstalled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ApplicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({favoritesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (favoritesRefs) db.favorites],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (favoritesRefs)
                    await $_getPrefetchedData<
                      Application,
                      $ApplicationsTable,
                      Favorite
                    >(
                      currentTable: table,
                      referencedTable: $$ApplicationsTableReferences
                          ._favoritesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ApplicationsTableReferences(
                            db,
                            table,
                            p0,
                          ).favoritesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.packageName == item.packageName,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ApplicationsTable,
      Application,
      $$ApplicationsTableFilterComposer,
      $$ApplicationsTableOrderingComposer,
      $$ApplicationsTableAnnotationComposer,
      $$ApplicationsTableCreateCompanionBuilder,
      $$ApplicationsTableUpdateCompanionBuilder,
      (Application, $$ApplicationsTableReferences),
      Application,
      PrefetchHooks Function({bool favoritesRefs})
    >;
typedef $$AppProfileRelationsTableCreateCompanionBuilder =
    AppProfileRelationsCompanion Function({
      Value<int> id,
      required int profileId,
      required String packageName,
      Value<bool> isEnabled,
      Value<String?> overlayConfigJson,
      Value<String?> blockedSectionsJson,
    });
typedef $$AppProfileRelationsTableUpdateCompanionBuilder =
    AppProfileRelationsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<String> packageName,
      Value<bool> isEnabled,
      Value<String?> overlayConfigJson,
      Value<String?> blockedSectionsJson,
    });

final class $$AppProfileRelationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AppProfileRelationsTable,
          AppProfileRelation
        > {
  $$AppProfileRelationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias(
        $_aliasNameGenerator(db.appProfileRelations.profileId, db.profiles.id),
      );

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppProfileRelationsTableFilterComposer
    extends Composer<_$AppDatabase, $AppProfileRelationsTable> {
  $$AppProfileRelationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overlayConfigJson => $composableBuilder(
    column: $table.overlayConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockedSectionsJson => $composableBuilder(
    column: $table.blockedSectionsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppProfileRelationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppProfileRelationsTable> {
  $$AppProfileRelationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overlayConfigJson => $composableBuilder(
    column: $table.overlayConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockedSectionsJson => $composableBuilder(
    column: $table.blockedSectionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppProfileRelationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppProfileRelationsTable> {
  $$AppProfileRelationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get overlayConfigJson => $composableBuilder(
    column: $table.overlayConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blockedSectionsJson => $composableBuilder(
    column: $table.blockedSectionsJson,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppProfileRelationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppProfileRelationsTable,
          AppProfileRelation,
          $$AppProfileRelationsTableFilterComposer,
          $$AppProfileRelationsTableOrderingComposer,
          $$AppProfileRelationsTableAnnotationComposer,
          $$AppProfileRelationsTableCreateCompanionBuilder,
          $$AppProfileRelationsTableUpdateCompanionBuilder,
          (AppProfileRelation, $$AppProfileRelationsTableReferences),
          AppProfileRelation,
          PrefetchHooks Function({bool profileId})
        > {
  $$AppProfileRelationsTableTableManager(
    _$AppDatabase db,
    $AppProfileRelationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppProfileRelationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppProfileRelationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AppProfileRelationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> overlayConfigJson = const Value.absent(),
                Value<String?> blockedSectionsJson = const Value.absent(),
              }) => AppProfileRelationsCompanion(
                id: id,
                profileId: profileId,
                packageName: packageName,
                isEnabled: isEnabled,
                overlayConfigJson: overlayConfigJson,
                blockedSectionsJson: blockedSectionsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String packageName,
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> overlayConfigJson = const Value.absent(),
                Value<String?> blockedSectionsJson = const Value.absent(),
              }) => AppProfileRelationsCompanion.insert(
                id: id,
                profileId: profileId,
                packageName: packageName,
                isEnabled: isEnabled,
                overlayConfigJson: overlayConfigJson,
                blockedSectionsJson: blockedSectionsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AppProfileRelationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable:
                                    $$AppProfileRelationsTableReferences
                                        ._profileIdTable(db),
                                referencedColumn:
                                    $$AppProfileRelationsTableReferences
                                        ._profileIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppProfileRelationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppProfileRelationsTable,
      AppProfileRelation,
      $$AppProfileRelationsTableFilterComposer,
      $$AppProfileRelationsTableOrderingComposer,
      $$AppProfileRelationsTableAnnotationComposer,
      $$AppProfileRelationsTableCreateCompanionBuilder,
      $$AppProfileRelationsTableUpdateCompanionBuilder,
      (AppProfileRelation, $$AppProfileRelationsTableReferences),
      AppProfileRelation,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$WebsiteRulesTableCreateCompanionBuilder =
    WebsiteRulesCompanion Function({
      Value<int> id,
      required int profileId,
      required String name,
      Value<int> blockingType,
      Value<bool> isAnywhereInUrl,
      Value<bool> isEnabled,
    });
typedef $$WebsiteRulesTableUpdateCompanionBuilder =
    WebsiteRulesCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<String> name,
      Value<int> blockingType,
      Value<bool> isAnywhereInUrl,
      Value<bool> isEnabled,
    });

final class $$WebsiteRulesTableReferences
    extends BaseReferences<_$AppDatabase, $WebsiteRulesTable, WebsiteRule> {
  $$WebsiteRulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias(
        $_aliasNameGenerator(db.websiteRules.profileId, db.profiles.id),
      );

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WebsiteRulesTableFilterComposer
    extends Composer<_$AppDatabase, $WebsiteRulesTable> {
  $$WebsiteRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get blockingType => $composableBuilder(
    column: $table.blockingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAnywhereInUrl => $composableBuilder(
    column: $table.isAnywhereInUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WebsiteRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $WebsiteRulesTable> {
  $$WebsiteRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get blockingType => $composableBuilder(
    column: $table.blockingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAnywhereInUrl => $composableBuilder(
    column: $table.isAnywhereInUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WebsiteRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WebsiteRulesTable> {
  $$WebsiteRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get blockingType => $composableBuilder(
    column: $table.blockingType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAnywhereInUrl => $composableBuilder(
    column: $table.isAnywhereInUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WebsiteRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WebsiteRulesTable,
          WebsiteRule,
          $$WebsiteRulesTableFilterComposer,
          $$WebsiteRulesTableOrderingComposer,
          $$WebsiteRulesTableAnnotationComposer,
          $$WebsiteRulesTableCreateCompanionBuilder,
          $$WebsiteRulesTableUpdateCompanionBuilder,
          (WebsiteRule, $$WebsiteRulesTableReferences),
          WebsiteRule,
          PrefetchHooks Function({bool profileId})
        > {
  $$WebsiteRulesTableTableManager(_$AppDatabase db, $WebsiteRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WebsiteRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WebsiteRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WebsiteRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> blockingType = const Value.absent(),
                Value<bool> isAnywhereInUrl = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => WebsiteRulesCompanion(
                id: id,
                profileId: profileId,
                name: name,
                blockingType: blockingType,
                isAnywhereInUrl: isAnywhereInUrl,
                isEnabled: isEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String name,
                Value<int> blockingType = const Value.absent(),
                Value<bool> isAnywhereInUrl = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => WebsiteRulesCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                blockingType: blockingType,
                isAnywhereInUrl: isAnywhereInUrl,
                isEnabled: isEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WebsiteRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable: $$WebsiteRulesTableReferences
                                    ._profileIdTable(db),
                                referencedColumn: $$WebsiteRulesTableReferences
                                    ._profileIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WebsiteRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WebsiteRulesTable,
      WebsiteRule,
      $$WebsiteRulesTableFilterComposer,
      $$WebsiteRulesTableOrderingComposer,
      $$WebsiteRulesTableAnnotationComposer,
      $$WebsiteRulesTableCreateCompanionBuilder,
      $$WebsiteRulesTableUpdateCompanionBuilder,
      (WebsiteRule, $$WebsiteRulesTableReferences),
      WebsiteRule,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$IntervalsTableCreateCompanionBuilder =
    IntervalsCompanion Function({
      Value<int> id,
      required int profileId,
      required int fromMinutes,
      required int toMinutes,
      Value<int?> parentId,
      Value<bool> isAllDayAuto,
      Value<bool> isEnabled,
    });
typedef $$IntervalsTableUpdateCompanionBuilder =
    IntervalsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<int> fromMinutes,
      Value<int> toMinutes,
      Value<int?> parentId,
      Value<bool> isAllDayAuto,
      Value<bool> isEnabled,
    });

final class $$IntervalsTableReferences
    extends BaseReferences<_$AppDatabase, $IntervalsTable, Interval> {
  $$IntervalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias(
        $_aliasNameGenerator(db.intervals.profileId, db.profiles.id),
      );

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IntervalsTableFilterComposer
    extends Composer<_$AppDatabase, $IntervalsTable> {
  $$IntervalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromMinutes => $composableBuilder(
    column: $table.fromMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toMinutes => $composableBuilder(
    column: $table.toMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDayAuto => $composableBuilder(
    column: $table.isAllDayAuto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntervalsTableOrderingComposer
    extends Composer<_$AppDatabase, $IntervalsTable> {
  $$IntervalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromMinutes => $composableBuilder(
    column: $table.fromMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toMinutes => $composableBuilder(
    column: $table.toMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDayAuto => $composableBuilder(
    column: $table.isAllDayAuto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntervalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntervalsTable> {
  $$IntervalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get fromMinutes => $composableBuilder(
    column: $table.fromMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toMinutes =>
      $composableBuilder(column: $table.toMinutes, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get isAllDayAuto => $composableBuilder(
    column: $table.isAllDayAuto,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IntervalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntervalsTable,
          Interval,
          $$IntervalsTableFilterComposer,
          $$IntervalsTableOrderingComposer,
          $$IntervalsTableAnnotationComposer,
          $$IntervalsTableCreateCompanionBuilder,
          $$IntervalsTableUpdateCompanionBuilder,
          (Interval, $$IntervalsTableReferences),
          Interval,
          PrefetchHooks Function({bool profileId})
        > {
  $$IntervalsTableTableManager(_$AppDatabase db, $IntervalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntervalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntervalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntervalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int> fromMinutes = const Value.absent(),
                Value<int> toMinutes = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<bool> isAllDayAuto = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => IntervalsCompanion(
                id: id,
                profileId: profileId,
                fromMinutes: fromMinutes,
                toMinutes: toMinutes,
                parentId: parentId,
                isAllDayAuto: isAllDayAuto,
                isEnabled: isEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required int fromMinutes,
                required int toMinutes,
                Value<int?> parentId = const Value.absent(),
                Value<bool> isAllDayAuto = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
              }) => IntervalsCompanion.insert(
                id: id,
                profileId: profileId,
                fromMinutes: fromMinutes,
                toMinutes: toMinutes,
                parentId: parentId,
                isAllDayAuto: isAllDayAuto,
                isEnabled: isEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$IntervalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable: $$IntervalsTableReferences
                                    ._profileIdTable(db),
                                referencedColumn: $$IntervalsTableReferences
                                    ._profileIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$IntervalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntervalsTable,
      Interval,
      $$IntervalsTableFilterComposer,
      $$IntervalsTableOrderingComposer,
      $$IntervalsTableAnnotationComposer,
      $$IntervalsTableCreateCompanionBuilder,
      $$IntervalsTableUpdateCompanionBuilder,
      (Interval, $$IntervalsTableReferences),
      Interval,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$WifiNetworksTableCreateCompanionBuilder =
    WifiNetworksCompanion Function({
      Value<int> id,
      required int profileId,
      required String ssid,
    });
typedef $$WifiNetworksTableUpdateCompanionBuilder =
    WifiNetworksCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<String> ssid,
    });

final class $$WifiNetworksTableReferences
    extends BaseReferences<_$AppDatabase, $WifiNetworksTable, WifiNetwork> {
  $$WifiNetworksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias(
        $_aliasNameGenerator(db.wifiNetworks.profileId, db.profiles.id),
      );

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WifiNetworksTableFilterComposer
    extends Composer<_$AppDatabase, $WifiNetworksTable> {
  $$WifiNetworksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ssid => $composableBuilder(
    column: $table.ssid,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WifiNetworksTableOrderingComposer
    extends Composer<_$AppDatabase, $WifiNetworksTable> {
  $$WifiNetworksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ssid => $composableBuilder(
    column: $table.ssid,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WifiNetworksTableAnnotationComposer
    extends Composer<_$AppDatabase, $WifiNetworksTable> {
  $$WifiNetworksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ssid =>
      $composableBuilder(column: $table.ssid, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WifiNetworksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WifiNetworksTable,
          WifiNetwork,
          $$WifiNetworksTableFilterComposer,
          $$WifiNetworksTableOrderingComposer,
          $$WifiNetworksTableAnnotationComposer,
          $$WifiNetworksTableCreateCompanionBuilder,
          $$WifiNetworksTableUpdateCompanionBuilder,
          (WifiNetwork, $$WifiNetworksTableReferences),
          WifiNetwork,
          PrefetchHooks Function({bool profileId})
        > {
  $$WifiNetworksTableTableManager(_$AppDatabase db, $WifiNetworksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WifiNetworksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WifiNetworksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WifiNetworksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<String> ssid = const Value.absent(),
              }) => WifiNetworksCompanion(
                id: id,
                profileId: profileId,
                ssid: ssid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int profileId,
                required String ssid,
              }) => WifiNetworksCompanion.insert(
                id: id,
                profileId: profileId,
                ssid: ssid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WifiNetworksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable: $$WifiNetworksTableReferences
                                    ._profileIdTable(db),
                                referencedColumn: $$WifiNetworksTableReferences
                                    ._profileIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WifiNetworksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WifiNetworksTable,
      WifiNetwork,
      $$WifiNetworksTableFilterComposer,
      $$WifiNetworksTableOrderingComposer,
      $$WifiNetworksTableAnnotationComposer,
      $$WifiNetworksTableCreateCompanionBuilder,
      $$WifiNetworksTableUpdateCompanionBuilder,
      (WifiNetwork, $$WifiNetworksTableReferences),
      WifiNetwork,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$RestrictedAccessEventsTableCreateCompanionBuilder =
    RestrictedAccessEventsCompanion Function({
      Value<int> id,
      required int occurredAt,
      required String dayStartDate,
      required String packageName,
      required int eventType,
      required int restrictionType,
    });
typedef $$RestrictedAccessEventsTableUpdateCompanionBuilder =
    RestrictedAccessEventsCompanion Function({
      Value<int> id,
      Value<int> occurredAt,
      Value<String> dayStartDate,
      Value<String> packageName,
      Value<int> eventType,
      Value<int> restrictionType,
    });

class $$RestrictedAccessEventsTableFilterComposer
    extends Composer<_$AppDatabase, $RestrictedAccessEventsTable> {
  $$RestrictedAccessEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayStartDate => $composableBuilder(
    column: $table.dayStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restrictionType => $composableBuilder(
    column: $table.restrictionType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RestrictedAccessEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $RestrictedAccessEventsTable> {
  $$RestrictedAccessEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayStartDate => $composableBuilder(
    column: $table.dayStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restrictionType => $composableBuilder(
    column: $table.restrictionType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestrictedAccessEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RestrictedAccessEventsTable> {
  $$RestrictedAccessEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayStartDate => $composableBuilder(
    column: $table.dayStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get restrictionType => $composableBuilder(
    column: $table.restrictionType,
    builder: (column) => column,
  );
}

class $$RestrictedAccessEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RestrictedAccessEventsTable,
          RestrictedAccessEvent,
          $$RestrictedAccessEventsTableFilterComposer,
          $$RestrictedAccessEventsTableOrderingComposer,
          $$RestrictedAccessEventsTableAnnotationComposer,
          $$RestrictedAccessEventsTableCreateCompanionBuilder,
          $$RestrictedAccessEventsTableUpdateCompanionBuilder,
          (
            RestrictedAccessEvent,
            BaseReferences<
              _$AppDatabase,
              $RestrictedAccessEventsTable,
              RestrictedAccessEvent
            >,
          ),
          RestrictedAccessEvent,
          PrefetchHooks Function()
        > {
  $$RestrictedAccessEventsTableTableManager(
    _$AppDatabase db,
    $RestrictedAccessEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestrictedAccessEventsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RestrictedAccessEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RestrictedAccessEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<String> dayStartDate = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<int> eventType = const Value.absent(),
                Value<int> restrictionType = const Value.absent(),
              }) => RestrictedAccessEventsCompanion(
                id: id,
                occurredAt: occurredAt,
                dayStartDate: dayStartDate,
                packageName: packageName,
                eventType: eventType,
                restrictionType: restrictionType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int occurredAt,
                required String dayStartDate,
                required String packageName,
                required int eventType,
                required int restrictionType,
              }) => RestrictedAccessEventsCompanion.insert(
                id: id,
                occurredAt: occurredAt,
                dayStartDate: dayStartDate,
                packageName: packageName,
                eventType: eventType,
                restrictionType: restrictionType,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RestrictedAccessEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RestrictedAccessEventsTable,
      RestrictedAccessEvent,
      $$RestrictedAccessEventsTableFilterComposer,
      $$RestrictedAccessEventsTableOrderingComposer,
      $$RestrictedAccessEventsTableAnnotationComposer,
      $$RestrictedAccessEventsTableCreateCompanionBuilder,
      $$RestrictedAccessEventsTableUpdateCompanionBuilder,
      (
        RestrictedAccessEvent,
        BaseReferences<
          _$AppDatabase,
          $RestrictedAccessEventsTable,
          RestrictedAccessEvent
        >,
      ),
      RestrictedAccessEvent,
      PrefetchHooks Function()
    >;
typedef $$LauncherFoldersTableCreateCompanionBuilder =
    LauncherFoldersCompanion Function({
      Value<int> id,
      required String name,
      required int orderIndex,
    });
typedef $$LauncherFoldersTableUpdateCompanionBuilder =
    LauncherFoldersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> orderIndex,
    });

final class $$LauncherFoldersTableReferences
    extends
        BaseReferences<_$AppDatabase, $LauncherFoldersTable, LauncherFolder> {
  $$LauncherFoldersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$FavoritesTable, List<Favorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: $_aliasNameGenerator(
      db.launcherFolders.id,
      db.favorites.folderId,
    ),
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LauncherFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $LauncherFoldersTable> {
  $$LauncherFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LauncherFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $LauncherFoldersTable> {
  $$LauncherFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LauncherFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LauncherFoldersTable> {
  $$LauncherFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LauncherFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LauncherFoldersTable,
          LauncherFolder,
          $$LauncherFoldersTableFilterComposer,
          $$LauncherFoldersTableOrderingComposer,
          $$LauncherFoldersTableAnnotationComposer,
          $$LauncherFoldersTableCreateCompanionBuilder,
          $$LauncherFoldersTableUpdateCompanionBuilder,
          (LauncherFolder, $$LauncherFoldersTableReferences),
          LauncherFolder,
          PrefetchHooks Function({bool favoritesRefs})
        > {
  $$LauncherFoldersTableTableManager(
    _$AppDatabase db,
    $LauncherFoldersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LauncherFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LauncherFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LauncherFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
              }) => LauncherFoldersCompanion(
                id: id,
                name: name,
                orderIndex: orderIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int orderIndex,
              }) => LauncherFoldersCompanion.insert(
                id: id,
                name: name,
                orderIndex: orderIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LauncherFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({favoritesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (favoritesRefs) db.favorites],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (favoritesRefs)
                    await $_getPrefetchedData<
                      LauncherFolder,
                      $LauncherFoldersTable,
                      Favorite
                    >(
                      currentTable: table,
                      referencedTable: $$LauncherFoldersTableReferences
                          ._favoritesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LauncherFoldersTableReferences(
                            db,
                            table,
                            p0,
                          ).favoritesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.folderId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LauncherFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LauncherFoldersTable,
      LauncherFolder,
      $$LauncherFoldersTableFilterComposer,
      $$LauncherFoldersTableOrderingComposer,
      $$LauncherFoldersTableAnnotationComposer,
      $$LauncherFoldersTableCreateCompanionBuilder,
      $$LauncherFoldersTableUpdateCompanionBuilder,
      (LauncherFolder, $$LauncherFoldersTableReferences),
      LauncherFolder,
      PrefetchHooks Function({bool favoritesRefs})
    >;
typedef $$FavoritesTableCreateCompanionBuilder =
    FavoritesCompanion Function({
      Value<int> id,
      required String packageName,
      required int orderIndex,
      Value<int?> folderId,
    });
typedef $$FavoritesTableUpdateCompanionBuilder =
    FavoritesCompanion Function({
      Value<int> id,
      Value<String> packageName,
      Value<int> orderIndex,
      Value<int?> folderId,
    });

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, Favorite> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ApplicationsTable _packageNameTable(_$AppDatabase db) =>
      db.applications.createAlias(
        $_aliasNameGenerator(
          db.favorites.packageName,
          db.applications.packageName,
        ),
      );

  $$ApplicationsTableProcessedTableManager get packageName {
    final $_column = $_itemColumn<String>('package_name')!;

    final manager = $$ApplicationsTableTableManager(
      $_db,
      $_db.applications,
    ).filter((f) => f.packageName.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packageNameTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LauncherFoldersTable _folderIdTable(_$AppDatabase db) =>
      db.launcherFolders.createAlias(
        $_aliasNameGenerator(db.favorites.folderId, db.launcherFolders.id),
      );

  $$LauncherFoldersTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$LauncherFoldersTableTableManager(
      $_db,
      $_db.launcherFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  $$ApplicationsTableFilterComposer get packageName {
    final $$ApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageName,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.packageName,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LauncherFoldersTableFilterComposer get folderId {
    final $$LauncherFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.launcherFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LauncherFoldersTableFilterComposer(
            $db: $db,
            $table: $db.launcherFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  $$ApplicationsTableOrderingComposer get packageName {
    final $$ApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageName,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.packageName,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LauncherFoldersTableOrderingComposer get folderId {
    final $$LauncherFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.launcherFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LauncherFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.launcherFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  $$ApplicationsTableAnnotationComposer get packageName {
    final $$ApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packageName,
      referencedTable: $db.applications,
      getReferencedColumn: (t) => t.packageName,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.applications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LauncherFoldersTableAnnotationComposer get folderId {
    final $$LauncherFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.launcherFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LauncherFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.launcherFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, $$FavoritesTableReferences),
          Favorite,
          PrefetchHooks Function({bool packageName, bool folderId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
              }) => FavoritesCompanion(
                id: id,
                packageName: packageName,
                orderIndex: orderIndex,
                folderId: folderId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String packageName,
                required int orderIndex,
                Value<int?> folderId = const Value.absent(),
              }) => FavoritesCompanion.insert(
                id: id,
                packageName: packageName,
                orderIndex: orderIndex,
                folderId: folderId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({packageName = false, folderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packageName) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.packageName,
                                referencedTable: $$FavoritesTableReferences
                                    ._packageNameTable(db),
                                referencedColumn: $$FavoritesTableReferences
                                    ._packageNameTable(db)
                                    .packageName,
                              )
                              as T;
                    }
                    if (folderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.folderId,
                                referencedTable: $$FavoritesTableReferences
                                    ._folderIdTable(db),
                                referencedColumn: $$FavoritesTableReferences
                                    ._folderIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, $$FavoritesTableReferences),
      Favorite,
      PrefetchHooks Function({bool packageName, bool folderId})
    >;
typedef $$AchievementsUnlockedTableCreateCompanionBuilder =
    AchievementsUnlockedCompanion Function({
      required String id,
      required int unlockedAt,
      Value<int> rowid,
    });
typedef $$AchievementsUnlockedTableUpdateCompanionBuilder =
    AchievementsUnlockedCompanion Function({
      Value<String> id,
      Value<int> unlockedAt,
      Value<int> rowid,
    });

class $$AchievementsUnlockedTableFilterComposer
    extends Composer<_$AppDatabase, $AchievementsUnlockedTable> {
  $$AchievementsUnlockedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementsUnlockedTableOrderingComposer
    extends Composer<_$AppDatabase, $AchievementsUnlockedTable> {
  $$AchievementsUnlockedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsUnlockedTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchievementsUnlockedTable> {
  $$AchievementsUnlockedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$AchievementsUnlockedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchievementsUnlockedTable,
          AchievementsUnlockedData,
          $$AchievementsUnlockedTableFilterComposer,
          $$AchievementsUnlockedTableOrderingComposer,
          $$AchievementsUnlockedTableAnnotationComposer,
          $$AchievementsUnlockedTableCreateCompanionBuilder,
          $$AchievementsUnlockedTableUpdateCompanionBuilder,
          (
            AchievementsUnlockedData,
            BaseReferences<
              _$AppDatabase,
              $AchievementsUnlockedTable,
              AchievementsUnlockedData
            >,
          ),
          AchievementsUnlockedData,
          PrefetchHooks Function()
        > {
  $$AchievementsUnlockedTableTableManager(
    _$AppDatabase db,
    $AchievementsUnlockedTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsUnlockedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsUnlockedTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AchievementsUnlockedTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsUnlockedCompanion(
                id: id,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int unlockedAt,
                Value<int> rowid = const Value.absent(),
              }) => AchievementsUnlockedCompanion.insert(
                id: id,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementsUnlockedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchievementsUnlockedTable,
      AchievementsUnlockedData,
      $$AchievementsUnlockedTableFilterComposer,
      $$AchievementsUnlockedTableOrderingComposer,
      $$AchievementsUnlockedTableAnnotationComposer,
      $$AchievementsUnlockedTableCreateCompanionBuilder,
      $$AchievementsUnlockedTableUpdateCompanionBuilder,
      (
        AchievementsUnlockedData,
        BaseReferences<
          _$AppDatabase,
          $AchievementsUnlockedTable,
          AchievementsUnlockedData
        >,
      ),
      AchievementsUnlockedData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$ApplicationsTableTableManager get applications =>
      $$ApplicationsTableTableManager(_db, _db.applications);
  $$AppProfileRelationsTableTableManager get appProfileRelations =>
      $$AppProfileRelationsTableTableManager(_db, _db.appProfileRelations);
  $$WebsiteRulesTableTableManager get websiteRules =>
      $$WebsiteRulesTableTableManager(_db, _db.websiteRules);
  $$IntervalsTableTableManager get intervals =>
      $$IntervalsTableTableManager(_db, _db.intervals);
  $$WifiNetworksTableTableManager get wifiNetworks =>
      $$WifiNetworksTableTableManager(_db, _db.wifiNetworks);
  $$RestrictedAccessEventsTableTableManager get restrictedAccessEvents =>
      $$RestrictedAccessEventsTableTableManager(
        _db,
        _db.restrictedAccessEvents,
      );
  $$LauncherFoldersTableTableManager get launcherFolders =>
      $$LauncherFoldersTableTableManager(_db, _db.launcherFolders);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$AchievementsUnlockedTableTableManager get achievementsUnlocked =>
      $$AchievementsUnlockedTableTableManager(_db, _db.achievementsUnlocked);
}
