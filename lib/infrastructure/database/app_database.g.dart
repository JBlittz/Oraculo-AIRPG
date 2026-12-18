// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChatSessionsTable extends ChatSessions
    with TableInfo<$ChatSessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promptIdMeta = const VerificationMeta(
    'promptId',
  );
  @override
  late final GeneratedColumn<String> promptId = GeneratedColumn<String>(
    'prompt_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promptVersionMeta = const VerificationMeta(
    'promptVersion',
  );
  @override
  late final GeneratedColumn<int> promptVersion = GeneratedColumn<int>(
    'prompt_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backgroundJsonMeta = const VerificationMeta(
    'backgroundJson',
  );
  @override
  late final GeneratedColumn<String> backgroundJson = GeneratedColumn<String>(
    'background_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backgroundLockedMeta = const VerificationMeta(
    'backgroundLocked',
  );
  @override
  late final GeneratedColumn<bool> backgroundLocked = GeneratedColumn<bool>(
    'background_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("background_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageStyleMeta = const VerificationMeta(
    'imageStyle',
  );
  @override
  late final GeneratedColumn<String> imageStyle = GeneratedColumn<String>(
    'image_style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _worldIdMeta = const VerificationMeta(
    'worldId',
  );
  @override
  late final GeneratedColumn<String> worldId = GeneratedColumn<String>(
    'world_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _characterJsonMeta = const VerificationMeta(
    'characterJson',
  );
  @override
  late final GeneratedColumn<String> characterJson = GeneratedColumn<String>(
    'character_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _combatJsonMeta = const VerificationMeta(
    'combatJson',
  );
  @override
  late final GeneratedColumn<String> combatJson = GeneratedColumn<String>(
    'combat_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _worldDocMeta = const VerificationMeta(
    'worldDoc',
  );
  @override
  late final GeneratedColumn<String> worldDoc = GeneratedColumn<String>(
    'world_doc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storyPlanMeta = const VerificationMeta(
    'storyPlan',
  );
  @override
  late final GeneratedColumn<String> storyPlan = GeneratedColumn<String>(
    'story_plan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setupStatusMeta = const VerificationMeta(
    'setupStatus',
  );
  @override
  late final GeneratedColumn<String> setupStatus = GeneratedColumn<String>(
    'setup_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ready'),
  );
  static const VerificationMeta _setupStepMeta = const VerificationMeta(
    'setupStep',
  );
  @override
  late final GeneratedColumn<int> setupStep = GeneratedColumn<int>(
    'setup_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _setupErrorMeta = const VerificationMeta(
    'setupError',
  );
  @override
  late final GeneratedColumn<String> setupError = GeneratedColumn<String>(
    'setup_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setupInputMeta = const VerificationMeta(
    'setupInput',
  );
  @override
  late final GeneratedColumn<String> setupInput = GeneratedColumn<String>(
    'setup_input',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directModeMeta = const VerificationMeta(
    'directMode',
  );
  @override
  late final GeneratedColumn<bool> directMode = GeneratedColumn<bool>(
    'direct_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("direct_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    createdAt,
    updatedAt,
    modelId,
    promptId,
    promptVersion,
    backgroundJson,
    backgroundLocked,
    imageStyle,
    worldId,
    characterJson,
    combatJson,
    worldDoc,
    storyPlan,
    setupStatus,
    setupStep,
    setupError,
    setupInput,
    directMode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('prompt_id')) {
      context.handle(
        _promptIdMeta,
        promptId.isAcceptableOrUnknown(data['prompt_id']!, _promptIdMeta),
      );
    }
    if (data.containsKey('prompt_version')) {
      context.handle(
        _promptVersionMeta,
        promptVersion.isAcceptableOrUnknown(
          data['prompt_version']!,
          _promptVersionMeta,
        ),
      );
    }
    if (data.containsKey('background_json')) {
      context.handle(
        _backgroundJsonMeta,
        backgroundJson.isAcceptableOrUnknown(
          data['background_json']!,
          _backgroundJsonMeta,
        ),
      );
    }
    if (data.containsKey('background_locked')) {
      context.handle(
        _backgroundLockedMeta,
        backgroundLocked.isAcceptableOrUnknown(
          data['background_locked']!,
          _backgroundLockedMeta,
        ),
      );
    }
    if (data.containsKey('image_style')) {
      context.handle(
        _imageStyleMeta,
        imageStyle.isAcceptableOrUnknown(data['image_style']!, _imageStyleMeta),
      );
    }
    if (data.containsKey('world_id')) {
      context.handle(
        _worldIdMeta,
        worldId.isAcceptableOrUnknown(data['world_id']!, _worldIdMeta),
      );
    }
    if (data.containsKey('character_json')) {
      context.handle(
        _characterJsonMeta,
        characterJson.isAcceptableOrUnknown(
          data['character_json']!,
          _characterJsonMeta,
        ),
      );
    }
    if (data.containsKey('combat_json')) {
      context.handle(
        _combatJsonMeta,
        combatJson.isAcceptableOrUnknown(data['combat_json']!, _combatJsonMeta),
      );
    }
    if (data.containsKey('world_doc')) {
      context.handle(
        _worldDocMeta,
        worldDoc.isAcceptableOrUnknown(data['world_doc']!, _worldDocMeta),
      );
    }
    if (data.containsKey('story_plan')) {
      context.handle(
        _storyPlanMeta,
        storyPlan.isAcceptableOrUnknown(data['story_plan']!, _storyPlanMeta),
      );
    }
    if (data.containsKey('setup_status')) {
      context.handle(
        _setupStatusMeta,
        setupStatus.isAcceptableOrUnknown(
          data['setup_status']!,
          _setupStatusMeta,
        ),
      );
    }
    if (data.containsKey('setup_step')) {
      context.handle(
        _setupStepMeta,
        setupStep.isAcceptableOrUnknown(data['setup_step']!, _setupStepMeta),
      );
    }
    if (data.containsKey('setup_error')) {
      context.handle(
        _setupErrorMeta,
        setupError.isAcceptableOrUnknown(data['setup_error']!, _setupErrorMeta),
      );
    }
    if (data.containsKey('setup_input')) {
      context.handle(
        _setupInputMeta,
        setupInput.isAcceptableOrUnknown(data['setup_input']!, _setupInputMeta),
      );
    }
    if (data.containsKey('direct_mode')) {
      context.handle(
        _directModeMeta,
        directMode.isAcceptableOrUnknown(data['direct_mode']!, _directModeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      ),
      promptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_id'],
      ),
      promptVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prompt_version'],
      ),
      backgroundJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background_json'],
      ),
      backgroundLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}background_locked'],
      )!,
      imageStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_style'],
      ),
      worldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}world_id'],
      ),
      characterJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_json'],
      ),
      combatJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}combat_json'],
      ),
      worldDoc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}world_doc'],
      ),
      storyPlan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_plan'],
      ),
      setupStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_status'],
      )!,
      setupStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}setup_step'],
      )!,
      setupError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_error'],
      ),
      setupInput: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_input'],
      ),
      directMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}direct_mode'],
      )!,
    );
  }

  @override
  $ChatSessionsTable createAlias(String alias) {
    return $ChatSessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? modelId;
  final String? promptId;
  final int? promptVersion;
  final String? backgroundJson;
  final bool backgroundLocked;
  final String? imageStyle;
  final String? worldId;
  final String? characterJson;
  final String? combatJson;
  final String? worldDoc;
  final String? storyPlan;
  final String setupStatus;
  final int setupStep;
  final String? setupError;
  final String? setupInput;
  final bool directMode;
  const SessionRow({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.modelId,
    this.promptId,
    this.promptVersion,
    this.backgroundJson,
    required this.backgroundLocked,
    this.imageStyle,
    this.worldId,
    this.characterJson,
    this.combatJson,
    this.worldDoc,
    this.storyPlan,
    required this.setupStatus,
    required this.setupStep,
    this.setupError,
    this.setupInput,
    required this.directMode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<String>(modelId);
    }
    if (!nullToAbsent || promptId != null) {
      map['prompt_id'] = Variable<String>(promptId);
    }
    if (!nullToAbsent || promptVersion != null) {
      map['prompt_version'] = Variable<int>(promptVersion);
    }
    if (!nullToAbsent || backgroundJson != null) {
      map['background_json'] = Variable<String>(backgroundJson);
    }
    map['background_locked'] = Variable<bool>(backgroundLocked);
    if (!nullToAbsent || imageStyle != null) {
      map['image_style'] = Variable<String>(imageStyle);
    }
    if (!nullToAbsent || worldId != null) {
      map['world_id'] = Variable<String>(worldId);
    }
    if (!nullToAbsent || characterJson != null) {
      map['character_json'] = Variable<String>(characterJson);
    }
    if (!nullToAbsent || combatJson != null) {
      map['combat_json'] = Variable<String>(combatJson);
    }
    if (!nullToAbsent || worldDoc != null) {
      map['world_doc'] = Variable<String>(worldDoc);
    }
    if (!nullToAbsent || storyPlan != null) {
      map['story_plan'] = Variable<String>(storyPlan);
    }
    map['setup_status'] = Variable<String>(setupStatus);
    map['setup_step'] = Variable<int>(setupStep);
    if (!nullToAbsent || setupError != null) {
      map['setup_error'] = Variable<String>(setupError);
    }
    if (!nullToAbsent || setupInput != null) {
      map['setup_input'] = Variable<String>(setupInput);
    }
    map['direct_mode'] = Variable<bool>(directMode);
    return map;
  }

  ChatSessionsCompanion toCompanion(bool nullToAbsent) {
    return ChatSessionsCompanion(
      id: Value(id),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      promptId: promptId == null && nullToAbsent
          ? const Value.absent()
          : Value(promptId),
      promptVersion: promptVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(promptVersion),
      backgroundJson: backgroundJson == null && nullToAbsent
          ? const Value.absent()
          : Value(backgroundJson),
      backgroundLocked: Value(backgroundLocked),
      imageStyle: imageStyle == null && nullToAbsent
          ? const Value.absent()
          : Value(imageStyle),
      worldId: worldId == null && nullToAbsent
          ? const Value.absent()
          : Value(worldId),
      characterJson: characterJson == null && nullToAbsent
          ? const Value.absent()
          : Value(characterJson),
      combatJson: combatJson == null && nullToAbsent
          ? const Value.absent()
          : Value(combatJson),
      worldDoc: worldDoc == null && nullToAbsent
          ? const Value.absent()
          : Value(worldDoc),
      storyPlan: storyPlan == null && nullToAbsent
          ? const Value.absent()
          : Value(storyPlan),
      setupStatus: Value(setupStatus),
      setupStep: Value(setupStep),
      setupError: setupError == null && nullToAbsent
          ? const Value.absent()
          : Value(setupError),
      setupInput: setupInput == null && nullToAbsent
          ? const Value.absent()
          : Value(setupInput),
      directMode: Value(directMode),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      modelId: serializer.fromJson<String?>(json['modelId']),
      promptId: serializer.fromJson<String?>(json['promptId']),
      promptVersion: serializer.fromJson<int?>(json['promptVersion']),
      backgroundJson: serializer.fromJson<String?>(json['backgroundJson']),
      backgroundLocked: serializer.fromJson<bool>(json['backgroundLocked']),
      imageStyle: serializer.fromJson<String?>(json['imageStyle']),
      worldId: serializer.fromJson<String?>(json['worldId']),
      characterJson: serializer.fromJson<String?>(json['characterJson']),
      combatJson: serializer.fromJson<String?>(json['combatJson']),
      worldDoc: serializer.fromJson<String?>(json['worldDoc']),
      storyPlan: serializer.fromJson<String?>(json['storyPlan']),
      setupStatus: serializer.fromJson<String>(json['setupStatus']),
      setupStep: serializer.fromJson<int>(json['setupStep']),
      setupError: serializer.fromJson<String?>(json['setupError']),
      setupInput: serializer.fromJson<String?>(json['setupInput']),
      directMode: serializer.fromJson<bool>(json['directMode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'modelId': serializer.toJson<String?>(modelId),
      'promptId': serializer.toJson<String?>(promptId),
      'promptVersion': serializer.toJson<int?>(promptVersion),
      'backgroundJson': serializer.toJson<String?>(backgroundJson),
      'backgroundLocked': serializer.toJson<bool>(backgroundLocked),
      'imageStyle': serializer.toJson<String?>(imageStyle),
      'worldId': serializer.toJson<String?>(worldId),
      'characterJson': serializer.toJson<String?>(characterJson),
      'combatJson': serializer.toJson<String?>(combatJson),
      'worldDoc': serializer.toJson<String?>(worldDoc),
      'storyPlan': serializer.toJson<String?>(storyPlan),
      'setupStatus': serializer.toJson<String>(setupStatus),
      'setupStep': serializer.toJson<int>(setupStep),
      'setupError': serializer.toJson<String?>(setupError),
      'setupInput': serializer.toJson<String?>(setupInput),
      'directMode': serializer.toJson<bool>(directMode),
    };
  }

  SessionRow copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> modelId = const Value.absent(),
    Value<String?> promptId = const Value.absent(),
    Value<int?> promptVersion = const Value.absent(),
    Value<String?> backgroundJson = const Value.absent(),
    bool? backgroundLocked,
    Value<String?> imageStyle = const Value.absent(),
    Value<String?> worldId = const Value.absent(),
    Value<String?> characterJson = const Value.absent(),
    Value<String?> combatJson = const Value.absent(),
    Value<String?> worldDoc = const Value.absent(),
    Value<String?> storyPlan = const Value.absent(),
    String? setupStatus,
    int? setupStep,
    Value<String?> setupError = const Value.absent(),
    Value<String?> setupInput = const Value.absent(),
    bool? directMode,
  }) => SessionRow(
    id: id ?? this.id,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    modelId: modelId.present ? modelId.value : this.modelId,
    promptId: promptId.present ? promptId.value : this.promptId,
    promptVersion: promptVersion.present
        ? promptVersion.value
        : this.promptVersion,
    backgroundJson: backgroundJson.present
        ? backgroundJson.value
        : this.backgroundJson,
    backgroundLocked: backgroundLocked ?? this.backgroundLocked,
    imageStyle: imageStyle.present ? imageStyle.value : this.imageStyle,
    worldId: worldId.present ? worldId.value : this.worldId,
    characterJson: characterJson.present
        ? characterJson.value
        : this.characterJson,
    combatJson: combatJson.present ? combatJson.value : this.combatJson,
    worldDoc: worldDoc.present ? worldDoc.value : this.worldDoc,
    storyPlan: storyPlan.present ? storyPlan.value : this.storyPlan,
    setupStatus: setupStatus ?? this.setupStatus,
    setupStep: setupStep ?? this.setupStep,
    setupError: setupError.present ? setupError.value : this.setupError,
    setupInput: setupInput.present ? setupInput.value : this.setupInput,
    directMode: directMode ?? this.directMode,
  );
  SessionRow copyWithCompanion(ChatSessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      promptId: data.promptId.present ? data.promptId.value : this.promptId,
      promptVersion: data.promptVersion.present
          ? data.promptVersion.value
          : this.promptVersion,
      backgroundJson: data.backgroundJson.present
          ? data.backgroundJson.value
          : this.backgroundJson,
      backgroundLocked: data.backgroundLocked.present
          ? data.backgroundLocked.value
          : this.backgroundLocked,
      imageStyle: data.imageStyle.present
          ? data.imageStyle.value
          : this.imageStyle,
      worldId: data.worldId.present ? data.worldId.value : this.worldId,
      characterJson: data.characterJson.present
          ? data.characterJson.value
          : this.characterJson,
      combatJson: data.combatJson.present
          ? data.combatJson.value
          : this.combatJson,
      worldDoc: data.worldDoc.present ? data.worldDoc.value : this.worldDoc,
      storyPlan: data.storyPlan.present ? data.storyPlan.value : this.storyPlan,
      setupStatus: data.setupStatus.present
          ? data.setupStatus.value
          : this.setupStatus,
      setupStep: data.setupStep.present ? data.setupStep.value : this.setupStep,
      setupError: data.setupError.present
          ? data.setupError.value
          : this.setupError,
      setupInput: data.setupInput.present
          ? data.setupInput.value
          : this.setupInput,
      directMode: data.directMode.present
          ? data.directMode.value
          : this.directMode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('modelId: $modelId, ')
          ..write('promptId: $promptId, ')
          ..write('promptVersion: $promptVersion, ')
          ..write('backgroundJson: $backgroundJson, ')
          ..write('backgroundLocked: $backgroundLocked, ')
          ..write('imageStyle: $imageStyle, ')
          ..write('worldId: $worldId, ')
          ..write('characterJson: $characterJson, ')
          ..write('combatJson: $combatJson, ')
          ..write('worldDoc: $worldDoc, ')
          ..write('storyPlan: $storyPlan, ')
          ..write('setupStatus: $setupStatus, ')
          ..write('setupStep: $setupStep, ')
          ..write('setupError: $setupError, ')
          ..write('setupInput: $setupInput, ')
          ..write('directMode: $directMode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    createdAt,
    updatedAt,
    modelId,
    promptId,
    promptVersion,
    backgroundJson,
    backgroundLocked,
    imageStyle,
    worldId,
    characterJson,
    combatJson,
    worldDoc,
    storyPlan,
    setupStatus,
    setupStep,
    setupError,
    setupInput,
    directMode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.modelId == this.modelId &&
          other.promptId == this.promptId &&
          other.promptVersion == this.promptVersion &&
          other.backgroundJson == this.backgroundJson &&
          other.backgroundLocked == this.backgroundLocked &&
          other.imageStyle == this.imageStyle &&
          other.worldId == this.worldId &&
          other.characterJson == this.characterJson &&
          other.combatJson == this.combatJson &&
          other.worldDoc == this.worldDoc &&
          other.storyPlan == this.storyPlan &&
          other.setupStatus == this.setupStatus &&
          other.setupStep == this.setupStep &&
          other.setupError == this.setupError &&
          other.setupInput == this.setupInput &&
          other.directMode == this.directMode);
}

class ChatSessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> modelId;
  final Value<String?> promptId;
  final Value<int?> promptVersion;
  final Value<String?> backgroundJson;
  final Value<bool> backgroundLocked;
  final Value<String?> imageStyle;
  final Value<String?> worldId;
  final Value<String?> characterJson;
  final Value<String?> combatJson;
  final Value<String?> worldDoc;
  final Value<String?> storyPlan;
  final Value<String> setupStatus;
  final Value<int> setupStep;
  final Value<String?> setupError;
  final Value<String?> setupInput;
  final Value<bool> directMode;
  final Value<int> rowid;
  const ChatSessionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.modelId = const Value.absent(),
    this.promptId = const Value.absent(),
    this.promptVersion = const Value.absent(),
    this.backgroundJson = const Value.absent(),
    this.backgroundLocked = const Value.absent(),
    this.imageStyle = const Value.absent(),
    this.worldId = const Value.absent(),
    this.characterJson = const Value.absent(),
    this.combatJson = const Value.absent(),
    this.worldDoc = const Value.absent(),
    this.storyPlan = const Value.absent(),
    this.setupStatus = const Value.absent(),
    this.setupStep = const Value.absent(),
    this.setupError = const Value.absent(),
    this.setupInput = const Value.absent(),
    this.directMode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatSessionsCompanion.insert({
    required String id,
    required String title,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.modelId = const Value.absent(),
    this.promptId = const Value.absent(),
    this.promptVersion = const Value.absent(),
    this.backgroundJson = const Value.absent(),
    this.backgroundLocked = const Value.absent(),
    this.imageStyle = const Value.absent(),
    this.worldId = const Value.absent(),
    this.characterJson = const Value.absent(),
    this.combatJson = const Value.absent(),
    this.worldDoc = const Value.absent(),
    this.storyPlan = const Value.absent(),
    this.setupStatus = const Value.absent(),
    this.setupStep = const Value.absent(),
    this.setupError = const Value.absent(),
    this.setupInput = const Value.absent(),
    this.directMode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? modelId,
    Expression<String>? promptId,
    Expression<int>? promptVersion,
    Expression<String>? backgroundJson,
    Expression<bool>? backgroundLocked,
    Expression<String>? imageStyle,
    Expression<String>? worldId,
    Expression<String>? characterJson,
    Expression<String>? combatJson,
    Expression<String>? worldDoc,
    Expression<String>? storyPlan,
    Expression<String>? setupStatus,
    Expression<int>? setupStep,
    Expression<String>? setupError,
    Expression<String>? setupInput,
    Expression<bool>? directMode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (modelId != null) 'model_id': modelId,
      if (promptId != null) 'prompt_id': promptId,
      if (promptVersion != null) 'prompt_version': promptVersion,
      if (backgroundJson != null) 'background_json': backgroundJson,
      if (backgroundLocked != null) 'background_locked': backgroundLocked,
      if (imageStyle != null) 'image_style': imageStyle,
      if (worldId != null) 'world_id': worldId,
      if (characterJson != null) 'character_json': characterJson,
      if (combatJson != null) 'combat_json': combatJson,
      if (worldDoc != null) 'world_doc': worldDoc,
      if (storyPlan != null) 'story_plan': storyPlan,
      if (setupStatus != null) 'setup_status': setupStatus,
      if (setupStep != null) 'setup_step': setupStep,
      if (setupError != null) 'setup_error': setupError,
      if (setupInput != null) 'setup_input': setupInput,
      if (directMode != null) 'direct_mode': directMode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? modelId,
    Value<String?>? promptId,
    Value<int?>? promptVersion,
    Value<String?>? backgroundJson,
    Value<bool>? backgroundLocked,
    Value<String?>? imageStyle,
    Value<String?>? worldId,
    Value<String?>? characterJson,
    Value<String?>? combatJson,
    Value<String?>? worldDoc,
    Value<String?>? storyPlan,
    Value<String>? setupStatus,
    Value<int>? setupStep,
    Value<String?>? setupError,
    Value<String?>? setupInput,
    Value<bool>? directMode,
    Value<int>? rowid,
  }) {
    return ChatSessionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      modelId: modelId ?? this.modelId,
      promptId: promptId ?? this.promptId,
      promptVersion: promptVersion ?? this.promptVersion,
      backgroundJson: backgroundJson ?? this.backgroundJson,
      backgroundLocked: backgroundLocked ?? this.backgroundLocked,
      imageStyle: imageStyle ?? this.imageStyle,
      worldId: worldId ?? this.worldId,
      characterJson: characterJson ?? this.characterJson,
      combatJson: combatJson ?? this.combatJson,
      worldDoc: worldDoc ?? this.worldDoc,
      storyPlan: storyPlan ?? this.storyPlan,
      setupStatus: setupStatus ?? this.setupStatus,
      setupStep: setupStep ?? this.setupStep,
      setupError: setupError ?? this.setupError,
      setupInput: setupInput ?? this.setupInput,
      directMode: directMode ?? this.directMode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (promptId.present) {
      map['prompt_id'] = Variable<String>(promptId.value);
    }
    if (promptVersion.present) {
      map['prompt_version'] = Variable<int>(promptVersion.value);
    }
    if (backgroundJson.present) {
      map['background_json'] = Variable<String>(backgroundJson.value);
    }
    if (backgroundLocked.present) {
      map['background_locked'] = Variable<bool>(backgroundLocked.value);
    }
    if (imageStyle.present) {
      map['image_style'] = Variable<String>(imageStyle.value);
    }
    if (worldId.present) {
      map['world_id'] = Variable<String>(worldId.value);
    }
    if (characterJson.present) {
      map['character_json'] = Variable<String>(characterJson.value);
    }
    if (combatJson.present) {
      map['combat_json'] = Variable<String>(combatJson.value);
    }
    if (worldDoc.present) {
      map['world_doc'] = Variable<String>(worldDoc.value);
    }
    if (storyPlan.present) {
      map['story_plan'] = Variable<String>(storyPlan.value);
    }
    if (setupStatus.present) {
      map['setup_status'] = Variable<String>(setupStatus.value);
    }
    if (setupStep.present) {
      map['setup_step'] = Variable<int>(setupStep.value);
    }
    if (setupError.present) {
      map['setup_error'] = Variable<String>(setupError.value);
    }
    if (setupInput.present) {
      map['setup_input'] = Variable<String>(setupInput.value);
    }
    if (directMode.present) {
      map['direct_mode'] = Variable<bool>(directMode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatSessionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('modelId: $modelId, ')
          ..write('promptId: $promptId, ')
          ..write('promptVersion: $promptVersion, ')
          ..write('backgroundJson: $backgroundJson, ')
          ..write('backgroundLocked: $backgroundLocked, ')
          ..write('imageStyle: $imageStyle, ')
          ..write('worldId: $worldId, ')
          ..write('characterJson: $characterJson, ')
          ..write('combatJson: $combatJson, ')
          ..write('worldDoc: $worldDoc, ')
          ..write('storyPlan: $storyPlan, ')
          ..write('setupStatus: $setupStatus, ')
          ..write('setupStep: $setupStep, ')
          ..write('setupError: $setupError, ')
          ..write('setupInput: $setupInput, ')
          ..write('directMode: $directMode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('complete'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metricsJsonMeta = const VerificationMeta(
    'metricsJson',
  );
  @override
  late final GeneratedColumn<String> metricsJson = GeneratedColumn<String>(
    'metrics_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    role,
    content,
    status,
    createdAt,
    modelId,
    metricsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('metrics_json')) {
      context.handle(
        _metricsJsonMeta,
        metricsJson.isAcceptableOrUnknown(
          data['metrics_json']!,
          _metricsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      ),
      metricsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metrics_json'],
      ),
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  final String id;
  final String sessionId;
  final String role;
  final String content;
  final String status;
  final DateTime createdAt;
  final String? modelId;
  final String? metricsJson;
  const MessageRow({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    required this.status,
    required this.createdAt,
    this.modelId,
    this.metricsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<String>(modelId);
    }
    if (!nullToAbsent || metricsJson != null) {
      map['metrics_json'] = Variable<String>(metricsJson);
    }
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      role: Value(role),
      content: Value(content),
      status: Value(status),
      createdAt: Value(createdAt),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      metricsJson: metricsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metricsJson),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modelId: serializer.fromJson<String?>(json['modelId']),
      metricsJson: serializer.fromJson<String?>(json['metricsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modelId': serializer.toJson<String?>(modelId),
      'metricsJson': serializer.toJson<String?>(metricsJson),
    };
  }

  MessageRow copyWith({
    String? id,
    String? sessionId,
    String? role,
    String? content,
    String? status,
    DateTime? createdAt,
    Value<String?> modelId = const Value.absent(),
    Value<String?> metricsJson = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    role: role ?? this.role,
    content: content ?? this.content,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    modelId: modelId.present ? modelId.value : this.modelId,
    metricsJson: metricsJson.present ? metricsJson.value : this.metricsJson,
  );
  MessageRow copyWithCompanion(ChatMessagesCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      metricsJson: data.metricsJson.present
          ? data.metricsJson.value
          : this.metricsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('modelId: $modelId, ')
          ..write('metricsJson: $metricsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    role,
    content,
    status,
    createdAt,
    modelId,
    metricsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.role == this.role &&
          other.content == this.content &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.modelId == this.modelId &&
          other.metricsJson == this.metricsJson);
}

class ChatMessagesCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> role;
  final Value<String> content;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String?> modelId;
  final Value<String?> metricsJson;
  final Value<int> rowid;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modelId = const Value.absent(),
    this.metricsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    required String id,
    required String sessionId,
    required String role,
    required String content,
    this.status = const Value.absent(),
    required DateTime createdAt,
    this.modelId = const Value.absent(),
    this.metricsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? modelId,
    Expression<String>? metricsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (modelId != null) 'model_id': modelId,
      if (metricsJson != null) 'metrics_json': metricsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? role,
    Value<String>? content,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String?>? modelId,
    Value<String?>? metricsJson,
    Value<int>? rowid,
  }) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      role: role ?? this.role,
      content: content ?? this.content,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      modelId: modelId ?? this.modelId,
      metricsJson: metricsJson ?? this.metricsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (metricsJson.present) {
      map['metrics_json'] = Variable<String>(metricsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('modelId: $modelId, ')
          ..write('metricsJson: $metricsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoryNotesTable extends MemoryNotes
    with TableInfo<$MemoryNotesTable, MemoryNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ai'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    body,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoryNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoryNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MemoryNotesTable createAlias(String alias) {
    return $MemoryNotesTable(attachedDatabase, alias);
  }
}

class MemoryNoteRow extends DataClass implements Insertable<MemoryNoteRow> {
  final String id;
  final String sessionId;
  final String body;
  final String source;
  final DateTime createdAt;
  const MemoryNoteRow({
    required this.id,
    required this.sessionId,
    required this.body,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['body'] = Variable<String>(body);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MemoryNotesCompanion toCompanion(bool nullToAbsent) {
    return MemoryNotesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      body: Value(body),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory MemoryNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryNoteRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      body: serializer.fromJson<String>(json['body']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'body': serializer.toJson<String>(body),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MemoryNoteRow copyWith({
    String? id,
    String? sessionId,
    String? body,
    String? source,
    DateTime? createdAt,
  }) => MemoryNoteRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    body: body ?? this.body,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  MemoryNoteRow copyWithCompanion(MemoryNotesCompanion data) {
    return MemoryNoteRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      body: data.body.present ? data.body.value : this.body,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryNoteRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('body: $body, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, body, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryNoteRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.body == this.body &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class MemoryNotesCompanion extends UpdateCompanion<MemoryNoteRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> body;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MemoryNotesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.body = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoryNotesCompanion.insert({
    required String id,
    required String sessionId,
    required String body,
    this.source = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<MemoryNoteRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? body,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (body != null) 'body': body,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoryNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? body,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MemoryNotesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      body: body ?? this.body,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryNotesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('body: $body, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GeneratedImagesTable extends GeneratedImages
    with TableInfo<$GeneratedImagesTable, ImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeneratedImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    fileName,
    kind,
    prompt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'generated_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GeneratedImagesTable createAlias(String alias) {
    return $GeneratedImagesTable(attachedDatabase, alias);
  }
}

class ImageRow extends DataClass implements Insertable<ImageRow> {
  final String id;
  final String sessionId;
  final String fileName;
  final String kind;
  final String prompt;
  final DateTime createdAt;
  const ImageRow({
    required this.id,
    required this.sessionId,
    required this.fileName,
    required this.kind,
    required this.prompt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['file_name'] = Variable<String>(fileName);
    map['kind'] = Variable<String>(kind);
    map['prompt'] = Variable<String>(prompt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GeneratedImagesCompanion toCompanion(bool nullToAbsent) {
    return GeneratedImagesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      fileName: Value(fileName),
      kind: Value(kind),
      prompt: Value(prompt),
      createdAt: Value(createdAt),
    );
  }

  factory ImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImageRow(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      kind: serializer.fromJson<String>(json['kind']),
      prompt: serializer.fromJson<String>(json['prompt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'fileName': serializer.toJson<String>(fileName),
      'kind': serializer.toJson<String>(kind),
      'prompt': serializer.toJson<String>(prompt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ImageRow copyWith({
    String? id,
    String? sessionId,
    String? fileName,
    String? kind,
    String? prompt,
    DateTime? createdAt,
  }) => ImageRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    fileName: fileName ?? this.fileName,
    kind: kind ?? this.kind,
    prompt: prompt ?? this.prompt,
    createdAt: createdAt ?? this.createdAt,
  );
  ImageRow copyWithCompanion(GeneratedImagesCompanion data) {
    return ImageRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      kind: data.kind.present ? data.kind.value : this.kind,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImageRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('fileName: $fileName, ')
          ..write('kind: $kind, ')
          ..write('prompt: $prompt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, fileName, kind, prompt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImageRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.fileName == this.fileName &&
          other.kind == this.kind &&
          other.prompt == this.prompt &&
          other.createdAt == this.createdAt);
}

class GeneratedImagesCompanion extends UpdateCompanion<ImageRow> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> fileName;
  final Value<String> kind;
  final Value<String> prompt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const GeneratedImagesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.kind = const Value.absent(),
    this.prompt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GeneratedImagesCompanion.insert({
    required String id,
    required String sessionId,
    required String fileName,
    required String kind,
    required String prompt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       fileName = Value(fileName),
       kind = Value(kind),
       prompt = Value(prompt),
       createdAt = Value(createdAt);
  static Insertable<ImageRow> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? fileName,
    Expression<String>? kind,
    Expression<String>? prompt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (fileName != null) 'file_name': fileName,
      if (kind != null) 'kind': kind,
      if (prompt != null) 'prompt': prompt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GeneratedImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? fileName,
    Value<String>? kind,
    Value<String>? prompt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return GeneratedImagesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      fileName: fileName ?? this.fileName,
      kind: kind ?? this.kind,
      prompt: prompt ?? this.prompt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeneratedImagesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('fileName: $fileName, ')
          ..write('kind: $kind, ')
          ..write('prompt: $prompt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelInstallationsTable extends ModelInstallations
    with TableInfo<$ModelInstallationsTable, InstallationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelInstallationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedBytesMeta = const VerificationMeta(
    'downloadedBytes',
  );
  @override
  late final GeneratedColumn<int> downloadedBytes = GeneratedColumn<int>(
    'downloaded_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedSha256Meta = const VerificationMeta(
    'verifiedSha256',
  );
  @override
  late final GeneratedColumn<String> verifiedSha256 = GeneratedColumn<String>(
    'verified_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    modelId,
    status,
    downloadedBytes,
    totalBytes,
    filePath,
    verifiedSha256,
    revision,
    errorMessage,
    installedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_installations';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstallationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('downloaded_bytes')) {
      context.handle(
        _downloadedBytesMeta,
        downloadedBytes.isAcceptableOrUnknown(
          data['downloaded_bytes']!,
          _downloadedBytesMeta,
        ),
      );
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('verified_sha256')) {
      context.handle(
        _verifiedSha256Meta,
        verifiedSha256.isAcceptableOrUnknown(
          data['verified_sha256']!,
          _verifiedSha256Meta,
        ),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {modelId};
  @override
  InstallationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstallationRow(
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      downloadedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_bytes'],
      )!,
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      verifiedSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verified_sha256'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ModelInstallationsTable createAlias(String alias) {
    return $ModelInstallationsTable(attachedDatabase, alias);
  }
}

class InstallationRow extends DataClass implements Insertable<InstallationRow> {
  final String modelId;
  final String status;
  final int downloadedBytes;
  final int totalBytes;
  final String? filePath;
  final String? verifiedSha256;
  final String? revision;
  final String? errorMessage;
  final DateTime? installedAt;
  final DateTime updatedAt;
  const InstallationRow({
    required this.modelId,
    required this.status,
    required this.downloadedBytes,
    required this.totalBytes,
    this.filePath,
    this.verifiedSha256,
    this.revision,
    this.errorMessage,
    this.installedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['model_id'] = Variable<String>(modelId);
    map['status'] = Variable<String>(status);
    map['downloaded_bytes'] = Variable<int>(downloadedBytes);
    map['total_bytes'] = Variable<int>(totalBytes);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || verifiedSha256 != null) {
      map['verified_sha256'] = Variable<String>(verifiedSha256);
    }
    if (!nullToAbsent || revision != null) {
      map['revision'] = Variable<String>(revision);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || installedAt != null) {
      map['installed_at'] = Variable<DateTime>(installedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ModelInstallationsCompanion toCompanion(bool nullToAbsent) {
    return ModelInstallationsCompanion(
      modelId: Value(modelId),
      status: Value(status),
      downloadedBytes: Value(downloadedBytes),
      totalBytes: Value(totalBytes),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      verifiedSha256: verifiedSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedSha256),
      revision: revision == null && nullToAbsent
          ? const Value.absent()
          : Value(revision),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      installedAt: installedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(installedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InstallationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstallationRow(
      modelId: serializer.fromJson<String>(json['modelId']),
      status: serializer.fromJson<String>(json['status']),
      downloadedBytes: serializer.fromJson<int>(json['downloadedBytes']),
      totalBytes: serializer.fromJson<int>(json['totalBytes']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      verifiedSha256: serializer.fromJson<String?>(json['verifiedSha256']),
      revision: serializer.fromJson<String?>(json['revision']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      installedAt: serializer.fromJson<DateTime?>(json['installedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'modelId': serializer.toJson<String>(modelId),
      'status': serializer.toJson<String>(status),
      'downloadedBytes': serializer.toJson<int>(downloadedBytes),
      'totalBytes': serializer.toJson<int>(totalBytes),
      'filePath': serializer.toJson<String?>(filePath),
      'verifiedSha256': serializer.toJson<String?>(verifiedSha256),
      'revision': serializer.toJson<String?>(revision),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'installedAt': serializer.toJson<DateTime?>(installedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InstallationRow copyWith({
    String? modelId,
    String? status,
    int? downloadedBytes,
    int? totalBytes,
    Value<String?> filePath = const Value.absent(),
    Value<String?> verifiedSha256 = const Value.absent(),
    Value<String?> revision = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    Value<DateTime?> installedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => InstallationRow(
    modelId: modelId ?? this.modelId,
    status: status ?? this.status,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    totalBytes: totalBytes ?? this.totalBytes,
    filePath: filePath.present ? filePath.value : this.filePath,
    verifiedSha256: verifiedSha256.present
        ? verifiedSha256.value
        : this.verifiedSha256,
    revision: revision.present ? revision.value : this.revision,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    installedAt: installedAt.present ? installedAt.value : this.installedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InstallationRow copyWithCompanion(ModelInstallationsCompanion data) {
    return InstallationRow(
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      status: data.status.present ? data.status.value : this.status,
      downloadedBytes: data.downloadedBytes.present
          ? data.downloadedBytes.value
          : this.downloadedBytes,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      verifiedSha256: data.verifiedSha256.present
          ? data.verifiedSha256.value
          : this.verifiedSha256,
      revision: data.revision.present ? data.revision.value : this.revision,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstallationRow(')
          ..write('modelId: $modelId, ')
          ..write('status: $status, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('filePath: $filePath, ')
          ..write('verifiedSha256: $verifiedSha256, ')
          ..write('revision: $revision, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('installedAt: $installedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    modelId,
    status,
    downloadedBytes,
    totalBytes,
    filePath,
    verifiedSha256,
    revision,
    errorMessage,
    installedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstallationRow &&
          other.modelId == this.modelId &&
          other.status == this.status &&
          other.downloadedBytes == this.downloadedBytes &&
          other.totalBytes == this.totalBytes &&
          other.filePath == this.filePath &&
          other.verifiedSha256 == this.verifiedSha256 &&
          other.revision == this.revision &&
          other.errorMessage == this.errorMessage &&
          other.installedAt == this.installedAt &&
          other.updatedAt == this.updatedAt);
}

class ModelInstallationsCompanion extends UpdateCompanion<InstallationRow> {
  final Value<String> modelId;
  final Value<String> status;
  final Value<int> downloadedBytes;
  final Value<int> totalBytes;
  final Value<String?> filePath;
  final Value<String?> verifiedSha256;
  final Value<String?> revision;
  final Value<String?> errorMessage;
  final Value<DateTime?> installedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ModelInstallationsCompanion({
    this.modelId = const Value.absent(),
    this.status = const Value.absent(),
    this.downloadedBytes = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.filePath = const Value.absent(),
    this.verifiedSha256 = const Value.absent(),
    this.revision = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelInstallationsCompanion.insert({
    required String modelId,
    required String status,
    this.downloadedBytes = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.filePath = const Value.absent(),
    this.verifiedSha256 = const Value.absent(),
    this.revision = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.installedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : modelId = Value(modelId),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<InstallationRow> custom({
    Expression<String>? modelId,
    Expression<String>? status,
    Expression<int>? downloadedBytes,
    Expression<int>? totalBytes,
    Expression<String>? filePath,
    Expression<String>? verifiedSha256,
    Expression<String>? revision,
    Expression<String>? errorMessage,
    Expression<DateTime>? installedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (modelId != null) 'model_id': modelId,
      if (status != null) 'status': status,
      if (downloadedBytes != null) 'downloaded_bytes': downloadedBytes,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (filePath != null) 'file_path': filePath,
      if (verifiedSha256 != null) 'verified_sha256': verifiedSha256,
      if (revision != null) 'revision': revision,
      if (errorMessage != null) 'error_message': errorMessage,
      if (installedAt != null) 'installed_at': installedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelInstallationsCompanion copyWith({
    Value<String>? modelId,
    Value<String>? status,
    Value<int>? downloadedBytes,
    Value<int>? totalBytes,
    Value<String?>? filePath,
    Value<String?>? verifiedSha256,
    Value<String?>? revision,
    Value<String?>? errorMessage,
    Value<DateTime?>? installedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ModelInstallationsCompanion(
      modelId: modelId ?? this.modelId,
      status: status ?? this.status,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      filePath: filePath ?? this.filePath,
      verifiedSha256: verifiedSha256 ?? this.verifiedSha256,
      revision: revision ?? this.revision,
      errorMessage: errorMessage ?? this.errorMessage,
      installedAt: installedAt ?? this.installedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (downloadedBytes.present) {
      map['downloaded_bytes'] = Variable<int>(downloadedBytes.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (verifiedSha256.present) {
      map['verified_sha256'] = Variable<String>(verifiedSha256.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelInstallationsCompanion(')
          ..write('modelId: $modelId, ')
          ..write('status: $status, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('filePath: $filePath, ')
          ..write('verifiedSha256: $verifiedSha256, ')
          ..write('revision: $revision, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('installedAt: $installedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChatSessionsTable chatSessions = $ChatSessionsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $MemoryNotesTable memoryNotes = $MemoryNotesTable(this);
  late final $GeneratedImagesTable generatedImages = $GeneratedImagesTable(
    this,
  );
  late final $ModelInstallationsTable modelInstallations =
      $ModelInstallationsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index idxMessagesSessionTime = Index(
    'idx_messages_session_time',
    'CREATE INDEX idx_messages_session_time ON chat_messages (session_id, created_at)',
  );
  late final Index idxMemorySessionTime = Index(
    'idx_memory_session_time',
    'CREATE INDEX idx_memory_session_time ON memory_notes (session_id, created_at)',
  );
  late final Index idxImagesSessionTime = Index(
    'idx_images_session_time',
    'CREATE INDEX idx_images_session_time ON generated_images (session_id, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    chatSessions,
    chatMessages,
    memoryNotes,
    generatedImages,
    modelInstallations,
    appSettings,
    idxMessagesSessionTime,
    idxMemorySessionTime,
    idxImagesSessionTime,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chat_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chat_messages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chat_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('memory_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chat_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('generated_images', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ChatSessionsTableCreateCompanionBuilder =
    ChatSessionsCompanion Function({
      required String id,
      required String title,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String?> modelId,
      Value<String?> promptId,
      Value<int?> promptVersion,
      Value<String?> backgroundJson,
      Value<bool> backgroundLocked,
      Value<String?> imageStyle,
      Value<String?> worldId,
      Value<String?> characterJson,
      Value<String?> combatJson,
      Value<String?> worldDoc,
      Value<String?> storyPlan,
      Value<String> setupStatus,
      Value<int> setupStep,
      Value<String?> setupError,
      Value<String?> setupInput,
      Value<bool> directMode,
      Value<int> rowid,
    });
typedef $$ChatSessionsTableUpdateCompanionBuilder =
    ChatSessionsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> modelId,
      Value<String?> promptId,
      Value<int?> promptVersion,
      Value<String?> backgroundJson,
      Value<bool> backgroundLocked,
      Value<String?> imageStyle,
      Value<String?> worldId,
      Value<String?> characterJson,
      Value<String?> combatJson,
      Value<String?> worldDoc,
      Value<String?> storyPlan,
      Value<String> setupStatus,
      Value<int> setupStep,
      Value<String?> setupError,
      Value<String?> setupInput,
      Value<bool> directMode,
      Value<int> rowid,
    });

final class $$ChatSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $ChatSessionsTable, SessionRow> {
  $$ChatSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChatMessagesTable, List<MessageRow>>
  _chatMessagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatMessages,
    aliasName: 'chat_sessions__id__chat_messages__session_id',
  );

  $$ChatMessagesTableProcessedTableManager get chatMessagesRefs {
    final manager = $$ChatMessagesTableTableManager(
      $_db,
      $_db.chatMessages,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatMessagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MemoryNotesTable, List<MemoryNoteRow>>
  _memoryNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.memoryNotes,
    aliasName: 'chat_sessions__id__memory_notes__session_id',
  );

  $$MemoryNotesTableProcessedTableManager get memoryNotesRefs {
    final manager = $$MemoryNotesTableTableManager(
      $_db,
      $_db.memoryNotes,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_memoryNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GeneratedImagesTable, List<ImageRow>>
  _generatedImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.generatedImages,
    aliasName: 'chat_sessions__id__generated_images__session_id',
  );

  $$GeneratedImagesTableProcessedTableManager get generatedImagesRefs {
    final manager = $$GeneratedImagesTableTableManager(
      $_db,
      $_db.generatedImages,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _generatedImagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChatSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatSessionsTable> {
  $$ChatSessionsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptId => $composableBuilder(
    column: $table.promptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backgroundJson => $composableBuilder(
    column: $table.backgroundJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get backgroundLocked => $composableBuilder(
    column: $table.backgroundLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageStyle => $composableBuilder(
    column: $table.imageStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get worldId => $composableBuilder(
    column: $table.worldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get characterJson => $composableBuilder(
    column: $table.characterJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get combatJson => $composableBuilder(
    column: $table.combatJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get worldDoc => $composableBuilder(
    column: $table.worldDoc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyPlan => $composableBuilder(
    column: $table.storyPlan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setupStatus => $composableBuilder(
    column: $table.setupStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setupStep => $composableBuilder(
    column: $table.setupStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setupError => $composableBuilder(
    column: $table.setupError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setupInput => $composableBuilder(
    column: $table.setupInput,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get directMode => $composableBuilder(
    column: $table.directMode,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chatMessagesRefs(
    Expression<bool> Function($$ChatMessagesTableFilterComposer f) f,
  ) {
    final $$ChatMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableFilterComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> memoryNotesRefs(
    Expression<bool> Function($$MemoryNotesTableFilterComposer f) f,
  ) {
    final $$MemoryNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoryNotes,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoryNotesTableFilterComposer(
            $db: $db,
            $table: $db.memoryNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> generatedImagesRefs(
    Expression<bool> Function($$GeneratedImagesTableFilterComposer f) f,
  ) {
    final $$GeneratedImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.generatedImages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeneratedImagesTableFilterComposer(
            $db: $db,
            $table: $db.generatedImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatSessionsTable> {
  $$ChatSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptId => $composableBuilder(
    column: $table.promptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backgroundJson => $composableBuilder(
    column: $table.backgroundJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get backgroundLocked => $composableBuilder(
    column: $table.backgroundLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageStyle => $composableBuilder(
    column: $table.imageStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get worldId => $composableBuilder(
    column: $table.worldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get characterJson => $composableBuilder(
    column: $table.characterJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get combatJson => $composableBuilder(
    column: $table.combatJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get worldDoc => $composableBuilder(
    column: $table.worldDoc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyPlan => $composableBuilder(
    column: $table.storyPlan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupStatus => $composableBuilder(
    column: $table.setupStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setupStep => $composableBuilder(
    column: $table.setupStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupError => $composableBuilder(
    column: $table.setupError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupInput => $composableBuilder(
    column: $table.setupInput,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get directMode => $composableBuilder(
    column: $table.directMode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatSessionsTable> {
  $$ChatSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get promptId =>
      $composableBuilder(column: $table.promptId, builder: (column) => column);

  GeneratedColumn<int> get promptVersion => $composableBuilder(
    column: $table.promptVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backgroundJson => $composableBuilder(
    column: $table.backgroundJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get backgroundLocked => $composableBuilder(
    column: $table.backgroundLocked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageStyle => $composableBuilder(
    column: $table.imageStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get worldId =>
      $composableBuilder(column: $table.worldId, builder: (column) => column);

  GeneratedColumn<String> get characterJson => $composableBuilder(
    column: $table.characterJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get combatJson => $composableBuilder(
    column: $table.combatJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get worldDoc =>
      $composableBuilder(column: $table.worldDoc, builder: (column) => column);

  GeneratedColumn<String> get storyPlan =>
      $composableBuilder(column: $table.storyPlan, builder: (column) => column);

  GeneratedColumn<String> get setupStatus => $composableBuilder(
    column: $table.setupStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get setupStep =>
      $composableBuilder(column: $table.setupStep, builder: (column) => column);

  GeneratedColumn<String> get setupError => $composableBuilder(
    column: $table.setupError,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setupInput => $composableBuilder(
    column: $table.setupInput,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get directMode => $composableBuilder(
    column: $table.directMode,
    builder: (column) => column,
  );

  Expression<T> chatMessagesRefs<T extends Object>(
    Expression<T> Function($$ChatMessagesTableAnnotationComposer a) f,
  ) {
    final $$ChatMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatMessages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> memoryNotesRefs<T extends Object>(
    Expression<T> Function($$MemoryNotesTableAnnotationComposer a) f,
  ) {
    final $$MemoryNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoryNotes,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoryNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.memoryNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> generatedImagesRefs<T extends Object>(
    Expression<T> Function($$GeneratedImagesTableAnnotationComposer a) f,
  ) {
    final $$GeneratedImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.generatedImages,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeneratedImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.generatedImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatSessionsTable,
          SessionRow,
          $$ChatSessionsTableFilterComposer,
          $$ChatSessionsTableOrderingComposer,
          $$ChatSessionsTableAnnotationComposer,
          $$ChatSessionsTableCreateCompanionBuilder,
          $$ChatSessionsTableUpdateCompanionBuilder,
          (SessionRow, $$ChatSessionsTableReferences),
          SessionRow,
          PrefetchHooks Function({
            bool chatMessagesRefs,
            bool memoryNotesRefs,
            bool generatedImagesRefs,
          })
        > {
  $$ChatSessionsTableTableManager(_$AppDatabase db, $ChatSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<String?> promptId = const Value.absent(),
                Value<int?> promptVersion = const Value.absent(),
                Value<String?> backgroundJson = const Value.absent(),
                Value<bool> backgroundLocked = const Value.absent(),
                Value<String?> imageStyle = const Value.absent(),
                Value<String?> worldId = const Value.absent(),
                Value<String?> characterJson = const Value.absent(),
                Value<String?> combatJson = const Value.absent(),
                Value<String?> worldDoc = const Value.absent(),
                Value<String?> storyPlan = const Value.absent(),
                Value<String> setupStatus = const Value.absent(),
                Value<int> setupStep = const Value.absent(),
                Value<String?> setupError = const Value.absent(),
                Value<String?> setupInput = const Value.absent(),
                Value<bool> directMode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatSessionsCompanion(
                id: id,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                modelId: modelId,
                promptId: promptId,
                promptVersion: promptVersion,
                backgroundJson: backgroundJson,
                backgroundLocked: backgroundLocked,
                imageStyle: imageStyle,
                worldId: worldId,
                characterJson: characterJson,
                combatJson: combatJson,
                worldDoc: worldDoc,
                storyPlan: storyPlan,
                setupStatus: setupStatus,
                setupStep: setupStep,
                setupError: setupError,
                setupInput: setupInput,
                directMode: directMode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> modelId = const Value.absent(),
                Value<String?> promptId = const Value.absent(),
                Value<int?> promptVersion = const Value.absent(),
                Value<String?> backgroundJson = const Value.absent(),
                Value<bool> backgroundLocked = const Value.absent(),
                Value<String?> imageStyle = const Value.absent(),
                Value<String?> worldId = const Value.absent(),
                Value<String?> characterJson = const Value.absent(),
                Value<String?> combatJson = const Value.absent(),
                Value<String?> worldDoc = const Value.absent(),
                Value<String?> storyPlan = const Value.absent(),
                Value<String> setupStatus = const Value.absent(),
                Value<int> setupStep = const Value.absent(),
                Value<String?> setupError = const Value.absent(),
                Value<String?> setupInput = const Value.absent(),
                Value<bool> directMode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatSessionsCompanion.insert(
                id: id,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                modelId: modelId,
                promptId: promptId,
                promptVersion: promptVersion,
                backgroundJson: backgroundJson,
                backgroundLocked: backgroundLocked,
                imageStyle: imageStyle,
                worldId: worldId,
                characterJson: characterJson,
                combatJson: combatJson,
                worldDoc: worldDoc,
                storyPlan: storyPlan,
                setupStatus: setupStatus,
                setupStep: setupStep,
                setupError: setupError,
                setupInput: setupInput,
                directMode: directMode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatSessionsTable, SessionRow>(table),
                  $$ChatSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                chatMessagesRefs = false,
                memoryNotesRefs = false,
                generatedImagesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chatMessagesRefs) db.chatMessages,
                    if (memoryNotesRefs) db.memoryNotes,
                    if (generatedImagesRefs) db.generatedImages,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chatMessagesRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionRow,
                          $ChatSessionsTable,
                          MessageRow,
                          $ChatMessagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChatSessionsTableReferences
                              ._chatMessagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).chatMessagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (memoryNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionRow,
                          $ChatSessionsTable,
                          MemoryNoteRow,
                          $MemoryNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChatSessionsTableReferences
                              ._memoryNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).memoryNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (generatedImagesRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionRow,
                          $ChatSessionsTable,
                          ImageRow,
                          $GeneratedImagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChatSessionsTableReferences
                              ._generatedImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).generatedImagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChatSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatSessionsTable,
      SessionRow,
      $$ChatSessionsTableFilterComposer,
      $$ChatSessionsTableOrderingComposer,
      $$ChatSessionsTableAnnotationComposer,
      $$ChatSessionsTableCreateCompanionBuilder,
      $$ChatSessionsTableUpdateCompanionBuilder,
      (SessionRow, $$ChatSessionsTableReferences),
      SessionRow,
      PrefetchHooks Function({
        bool chatMessagesRefs,
        bool memoryNotesRefs,
        bool generatedImagesRefs,
      })
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      required String id,
      required String sessionId,
      required String role,
      required String content,
      Value<String> status,
      required DateTime createdAt,
      Value<String?> modelId,
      Value<String?> metricsJson,
      Value<int> rowid,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> role,
      Value<String> content,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> modelId,
      Value<String?> metricsJson,
      Value<int> rowid,
    });

final class $$ChatMessagesTableReferences
    extends BaseReferences<_$AppDatabase, $ChatMessagesTable, MessageRow> {
  $$ChatMessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChatSessionsTable _sessionIdTable(_$AppDatabase db) => db.chatSessions
      .createAlias('chat_messages__session_id__chat_sessions__id');

  $$ChatSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$ChatSessionsTableTableManager(
      $_db,
      $_db.chatSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatSessionsTableFilterComposer get sessionId {
    final $$ChatSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableFilterComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatSessionsTableOrderingComposer get sessionId {
    final $$ChatSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get metricsJson => $composableBuilder(
    column: $table.metricsJson,
    builder: (column) => column,
  );

  $$ChatSessionsTableAnnotationComposer get sessionId {
    final $$ChatSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          MessageRow,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (MessageRow, $$ChatMessagesTableReferences),
          MessageRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<String?> metricsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                status: status,
                createdAt: createdAt,
                modelId: modelId,
                metricsJson: metricsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String role,
                required String content,
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                Value<String?> modelId = const Value.absent(),
                Value<String?> metricsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion.insert(
                id: id,
                sessionId: sessionId,
                role: role,
                content: content,
                status: status,
                createdAt: createdAt,
                modelId: modelId,
                metricsJson: metricsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatMessagesTable, MessageRow>(table),
                  $$ChatMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$ChatMessagesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$ChatMessagesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      MessageRow,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (MessageRow, $$ChatMessagesTableReferences),
      MessageRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$MemoryNotesTableCreateCompanionBuilder =
    MemoryNotesCompanion Function({
      required String id,
      required String sessionId,
      required String body,
      Value<String> source,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MemoryNotesTableUpdateCompanionBuilder =
    MemoryNotesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> body,
      Value<String> source,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MemoryNotesTableReferences
    extends BaseReferences<_$AppDatabase, $MemoryNotesTable, MemoryNoteRow> {
  $$MemoryNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChatSessionsTable _sessionIdTable(_$AppDatabase db) => db.chatSessions
      .createAlias('memory_notes__session_id__chat_sessions__id');

  $$ChatSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$ChatSessionsTableTableManager(
      $_db,
      $_db.chatSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MemoryNotesTableFilterComposer
    extends Composer<_$AppDatabase, $MemoryNotesTable> {
  $$MemoryNotesTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatSessionsTableFilterComposer get sessionId {
    final $$ChatSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableFilterComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoryNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoryNotesTable> {
  $$MemoryNotesTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatSessionsTableOrderingComposer get sessionId {
    final $$ChatSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoryNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoryNotesTable> {
  $$MemoryNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChatSessionsTableAnnotationComposer get sessionId {
    final $$ChatSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoryNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemoryNotesTable,
          MemoryNoteRow,
          $$MemoryNotesTableFilterComposer,
          $$MemoryNotesTableOrderingComposer,
          $$MemoryNotesTableAnnotationComposer,
          $$MemoryNotesTableCreateCompanionBuilder,
          $$MemoryNotesTableUpdateCompanionBuilder,
          (MemoryNoteRow, $$MemoryNotesTableReferences),
          MemoryNoteRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$MemoryNotesTableTableManager(_$AppDatabase db, $MemoryNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoryNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoryNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoryNotesCompanion(
                id: id,
                sessionId: sessionId,
                body: body,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String body,
                Value<String> source = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MemoryNotesCompanion.insert(
                id: id,
                sessionId: sessionId,
                body: body,
                source: source,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemoryNotesTable, MemoryNoteRow>(table),
                  $$MemoryNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$MemoryNotesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$MemoryNotesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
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

typedef $$MemoryNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemoryNotesTable,
      MemoryNoteRow,
      $$MemoryNotesTableFilterComposer,
      $$MemoryNotesTableOrderingComposer,
      $$MemoryNotesTableAnnotationComposer,
      $$MemoryNotesTableCreateCompanionBuilder,
      $$MemoryNotesTableUpdateCompanionBuilder,
      (MemoryNoteRow, $$MemoryNotesTableReferences),
      MemoryNoteRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$GeneratedImagesTableCreateCompanionBuilder =
    GeneratedImagesCompanion Function({
      required String id,
      required String sessionId,
      required String fileName,
      required String kind,
      required String prompt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$GeneratedImagesTableUpdateCompanionBuilder =
    GeneratedImagesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> fileName,
      Value<String> kind,
      Value<String> prompt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$GeneratedImagesTableReferences
    extends BaseReferences<_$AppDatabase, $GeneratedImagesTable, ImageRow> {
  $$GeneratedImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatSessionsTable _sessionIdTable(_$AppDatabase db) => db.chatSessions
      .createAlias('generated_images__session_id__chat_sessions__id');

  $$ChatSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$ChatSessionsTableTableManager(
      $_db,
      $_db.chatSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GeneratedImagesTableFilterComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatSessionsTableFilterComposer get sessionId {
    final $$ChatSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableFilterComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatSessionsTableOrderingComposer get sessionId {
    final $$ChatSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeneratedImagesTable> {
  $$GeneratedImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChatSessionsTableAnnotationComposer get sessionId {
    final $$ChatSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.chatSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeneratedImagesTable,
          ImageRow,
          $$GeneratedImagesTableFilterComposer,
          $$GeneratedImagesTableOrderingComposer,
          $$GeneratedImagesTableAnnotationComposer,
          $$GeneratedImagesTableCreateCompanionBuilder,
          $$GeneratedImagesTableUpdateCompanionBuilder,
          (ImageRow, $$GeneratedImagesTableReferences),
          ImageRow,
          PrefetchHooks Function({bool sessionId})
        > {
  $$GeneratedImagesTableTableManager(
    _$AppDatabase db,
    $GeneratedImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeneratedImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeneratedImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeneratedImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GeneratedImagesCompanion(
                id: id,
                sessionId: sessionId,
                fileName: fileName,
                kind: kind,
                prompt: prompt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String fileName,
                required String kind,
                required String prompt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => GeneratedImagesCompanion.insert(
                id: id,
                sessionId: sessionId,
                fileName: fileName,
                kind: kind,
                prompt: prompt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GeneratedImagesTable, ImageRow>(table),
                  $$GeneratedImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$GeneratedImagesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$GeneratedImagesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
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

typedef $$GeneratedImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeneratedImagesTable,
      ImageRow,
      $$GeneratedImagesTableFilterComposer,
      $$GeneratedImagesTableOrderingComposer,
      $$GeneratedImagesTableAnnotationComposer,
      $$GeneratedImagesTableCreateCompanionBuilder,
      $$GeneratedImagesTableUpdateCompanionBuilder,
      (ImageRow, $$GeneratedImagesTableReferences),
      ImageRow,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$ModelInstallationsTableCreateCompanionBuilder =
    ModelInstallationsCompanion Function({
      required String modelId,
      required String status,
      Value<int> downloadedBytes,
      Value<int> totalBytes,
      Value<String?> filePath,
      Value<String?> verifiedSha256,
      Value<String?> revision,
      Value<String?> errorMessage,
      Value<DateTime?> installedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ModelInstallationsTableUpdateCompanionBuilder =
    ModelInstallationsCompanion Function({
      Value<String> modelId,
      Value<String> status,
      Value<int> downloadedBytes,
      Value<int> totalBytes,
      Value<String?> filePath,
      Value<String?> verifiedSha256,
      Value<String?> revision,
      Value<String?> errorMessage,
      Value<DateTime?> installedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ModelInstallationsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelInstallationsTable> {
  $$ModelInstallationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verifiedSha256 => $composableBuilder(
    column: $table.verifiedSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelInstallationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelInstallationsTable> {
  $$ModelInstallationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verifiedSha256 => $composableBuilder(
    column: $table.verifiedSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelInstallationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelInstallationsTable> {
  $$ModelInstallationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get verifiedSha256 => $composableBuilder(
    column: $table.verifiedSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ModelInstallationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelInstallationsTable,
          InstallationRow,
          $$ModelInstallationsTableFilterComposer,
          $$ModelInstallationsTableOrderingComposer,
          $$ModelInstallationsTableAnnotationComposer,
          $$ModelInstallationsTableCreateCompanionBuilder,
          $$ModelInstallationsTableUpdateCompanionBuilder,
          (
            InstallationRow,
            BaseReferences<
              _$AppDatabase,
              $ModelInstallationsTable,
              InstallationRow
            >,
          ),
          InstallationRow,
          PrefetchHooks Function()
        > {
  $$ModelInstallationsTableTableManager(
    _$AppDatabase db,
    $ModelInstallationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelInstallationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelInstallationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelInstallationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> modelId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> downloadedBytes = const Value.absent(),
                Value<int> totalBytes = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> verifiedSha256 = const Value.absent(),
                Value<String?> revision = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime?> installedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelInstallationsCompanion(
                modelId: modelId,
                status: status,
                downloadedBytes: downloadedBytes,
                totalBytes: totalBytes,
                filePath: filePath,
                verifiedSha256: verifiedSha256,
                revision: revision,
                errorMessage: errorMessage,
                installedAt: installedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String modelId,
                required String status,
                Value<int> downloadedBytes = const Value.absent(),
                Value<int> totalBytes = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> verifiedSha256 = const Value.absent(),
                Value<String?> revision = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime?> installedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ModelInstallationsCompanion.insert(
                modelId: modelId,
                status: status,
                downloadedBytes: downloadedBytes,
                totalBytes: totalBytes,
                filePath: filePath,
                verifiedSha256: verifiedSha256,
                revision: revision,
                errorMessage: errorMessage,
                installedAt: installedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ModelInstallationsTable, InstallationRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ModelInstallationsTable,
                    InstallationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelInstallationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelInstallationsTable,
      InstallationRow,
      $$ModelInstallationsTableFilterComposer,
      $$ModelInstallationsTableOrderingComposer,
      $$ModelInstallationsTableAnnotationComposer,
      $$ModelInstallationsTableCreateCompanionBuilder,
      $$ModelInstallationsTableUpdateCompanionBuilder,
      (
        InstallationRow,
        BaseReferences<
          _$AppDatabase,
          $ModelInstallationsTable,
          InstallationRow
        >,
      ),
      InstallationRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChatSessionsTableTableManager get chatSessions =>
      $$ChatSessionsTableTableManager(_db, _db.chatSessions);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$MemoryNotesTableTableManager get memoryNotes =>
      $$MemoryNotesTableTableManager(_db, _db.memoryNotes);
  $$GeneratedImagesTableTableManager get generatedImages =>
      $$GeneratedImagesTableTableManager(_db, _db.generatedImages);
  $$ModelInstallationsTableTableManager get modelInstallations =>
      $$ModelInstallationsTableTableManager(_db, _db.modelInstallations);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
