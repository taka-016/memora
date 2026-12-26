// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_database.dart';

// ignore_for_file: type=lint
class Members extends Table with TableInfo<Members, SqliteMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Members(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hiraganaFirstNameMeta = const VerificationMeta(
    'hiraganaFirstName',
  );
  late final GeneratedColumn<String> hiraganaFirstName =
      GeneratedColumn<String>(
        'hiragana_first_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _hiraganaLastNameMeta = const VerificationMeta(
    'hiraganaLastName',
  );
  late final GeneratedColumn<String> hiraganaLastName = GeneratedColumn<String>(
    'hiragana_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kanjiFirstNameMeta = const VerificationMeta(
    'kanjiFirstName',
  );
  late final GeneratedColumn<String> kanjiFirstName = GeneratedColumn<String>(
    'kanji_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kanjiLastNameMeta = const VerificationMeta(
    'kanjiLastName',
  );
  late final GeneratedColumn<String> kanjiLastName = GeneratedColumn<String>(
    'kanji_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _birthdayMeta = const VerificationMeta(
    'birthday',
  );
  late final GeneratedColumn<int> birthday = GeneratedColumn<int>(
    'birthday',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    accountId,
    ownerId,
    hiraganaFirstName,
    hiraganaLastName,
    kanjiFirstName,
    kanjiLastName,
    firstName,
    lastName,
    displayName,
    type,
    birthday,
    gender,
    email,
    phoneNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('hiragana_first_name')) {
      context.handle(
        _hiraganaFirstNameMeta,
        hiraganaFirstName.isAcceptableOrUnknown(
          data['hiragana_first_name']!,
          _hiraganaFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('hiragana_last_name')) {
      context.handle(
        _hiraganaLastNameMeta,
        hiraganaLastName.isAcceptableOrUnknown(
          data['hiragana_last_name']!,
          _hiraganaLastNameMeta,
        ),
      );
    }
    if (data.containsKey('kanji_first_name')) {
      context.handle(
        _kanjiFirstNameMeta,
        kanjiFirstName.isAcceptableOrUnknown(
          data['kanji_first_name']!,
          _kanjiFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('kanji_last_name')) {
      context.handle(
        _kanjiLastNameMeta,
        kanjiLastName.isAcceptableOrUnknown(
          data['kanji_last_name']!,
          _kanjiLastNameMeta,
        ),
      );
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('birthday')) {
      context.handle(
        _birthdayMeta,
        birthday.isAcceptableOrUnknown(data['birthday']!, _birthdayMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {accountId},
  ];
  @override
  SqliteMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteMemberRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      hiraganaFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hiragana_first_name'],
      ),
      hiraganaLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hiragana_last_name'],
      ),
      kanjiFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_first_name'],
      ),
      kanjiLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_last_name'],
      ),
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      birthday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birthday'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
    );
  }

  @override
  Members createAlias(String alias) {
    return Members(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(account_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteMemberRow extends DataClass implements Insertable<SqliteMemberRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String? accountId;
  final String? ownerId;
  final String? hiraganaFirstName;
  final String? hiraganaLastName;
  final String? kanjiFirstName;
  final String? kanjiLastName;
  final String? firstName;
  final String? lastName;
  final String displayName;
  final String? type;
  final int? birthday;
  final String? gender;
  final String? email;
  final String? phoneNumber;
  const SqliteMemberRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    this.accountId,
    this.ownerId,
    this.hiraganaFirstName,
    this.hiraganaLastName,
    this.kanjiFirstName,
    this.kanjiLastName,
    this.firstName,
    this.lastName,
    required this.displayName,
    this.type,
    this.birthday,
    this.gender,
    this.email,
    this.phoneNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || hiraganaFirstName != null) {
      map['hiragana_first_name'] = Variable<String>(hiraganaFirstName);
    }
    if (!nullToAbsent || hiraganaLastName != null) {
      map['hiragana_last_name'] = Variable<String>(hiraganaLastName);
    }
    if (!nullToAbsent || kanjiFirstName != null) {
      map['kanji_first_name'] = Variable<String>(kanjiFirstName);
    }
    if (!nullToAbsent || kanjiLastName != null) {
      map['kanji_last_name'] = Variable<String>(kanjiLastName);
    }
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || birthday != null) {
      map['birthday'] = Variable<int>(birthday);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      hiraganaFirstName: hiraganaFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(hiraganaFirstName),
      hiraganaLastName: hiraganaLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(hiraganaLastName),
      kanjiFirstName: kanjiFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(kanjiFirstName),
      kanjiLastName: kanjiLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(kanjiLastName),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      displayName: Value(displayName),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      birthday: birthday == null && nullToAbsent
          ? const Value.absent()
          : Value(birthday),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
    );
  }

  factory SqliteMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteMemberRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String?>(json['account_id']),
      ownerId: serializer.fromJson<String?>(json['owner_id']),
      hiraganaFirstName: serializer.fromJson<String?>(
        json['hiragana_first_name'],
      ),
      hiraganaLastName: serializer.fromJson<String?>(
        json['hiragana_last_name'],
      ),
      kanjiFirstName: serializer.fromJson<String?>(json['kanji_first_name']),
      kanjiLastName: serializer.fromJson<String?>(json['kanji_last_name']),
      firstName: serializer.fromJson<String?>(json['first_name']),
      lastName: serializer.fromJson<String?>(json['last_name']),
      displayName: serializer.fromJson<String>(json['display_name']),
      type: serializer.fromJson<String?>(json['type']),
      birthday: serializer.fromJson<int?>(json['birthday']),
      gender: serializer.fromJson<String?>(json['gender']),
      email: serializer.fromJson<String?>(json['email']),
      phoneNumber: serializer.fromJson<String?>(json['phone_number']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'account_id': serializer.toJson<String?>(accountId),
      'owner_id': serializer.toJson<String?>(ownerId),
      'hiragana_first_name': serializer.toJson<String?>(hiraganaFirstName),
      'hiragana_last_name': serializer.toJson<String?>(hiraganaLastName),
      'kanji_first_name': serializer.toJson<String?>(kanjiFirstName),
      'kanji_last_name': serializer.toJson<String?>(kanjiLastName),
      'first_name': serializer.toJson<String?>(firstName),
      'last_name': serializer.toJson<String?>(lastName),
      'display_name': serializer.toJson<String>(displayName),
      'type': serializer.toJson<String?>(type),
      'birthday': serializer.toJson<int?>(birthday),
      'gender': serializer.toJson<String?>(gender),
      'email': serializer.toJson<String?>(email),
      'phone_number': serializer.toJson<String?>(phoneNumber),
    };
  }

  SqliteMemberRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    Value<String?> accountId = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    Value<String?> hiraganaFirstName = const Value.absent(),
    Value<String?> hiraganaLastName = const Value.absent(),
    Value<String?> kanjiFirstName = const Value.absent(),
    Value<String?> kanjiLastName = const Value.absent(),
    Value<String?> firstName = const Value.absent(),
    Value<String?> lastName = const Value.absent(),
    String? displayName,
    Value<String?> type = const Value.absent(),
    Value<int?> birthday = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> phoneNumber = const Value.absent(),
  }) => SqliteMemberRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    accountId: accountId.present ? accountId.value : this.accountId,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    hiraganaFirstName: hiraganaFirstName.present
        ? hiraganaFirstName.value
        : this.hiraganaFirstName,
    hiraganaLastName: hiraganaLastName.present
        ? hiraganaLastName.value
        : this.hiraganaLastName,
    kanjiFirstName: kanjiFirstName.present
        ? kanjiFirstName.value
        : this.kanjiFirstName,
    kanjiLastName: kanjiLastName.present
        ? kanjiLastName.value
        : this.kanjiLastName,
    firstName: firstName.present ? firstName.value : this.firstName,
    lastName: lastName.present ? lastName.value : this.lastName,
    displayName: displayName ?? this.displayName,
    type: type.present ? type.value : this.type,
    birthday: birthday.present ? birthday.value : this.birthday,
    gender: gender.present ? gender.value : this.gender,
    email: email.present ? email.value : this.email,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
  );
  SqliteMemberRow copyWithCompanion(MembersCompanion data) {
    return SqliteMemberRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      hiraganaFirstName: data.hiraganaFirstName.present
          ? data.hiraganaFirstName.value
          : this.hiraganaFirstName,
      hiraganaLastName: data.hiraganaLastName.present
          ? data.hiraganaLastName.value
          : this.hiraganaLastName,
      kanjiFirstName: data.kanjiFirstName.present
          ? data.kanjiFirstName.value
          : this.kanjiFirstName,
      kanjiLastName: data.kanjiLastName.present
          ? data.kanjiLastName.value
          : this.kanjiLastName,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      type: data.type.present ? data.type.value : this.type,
      birthday: data.birthday.present ? data.birthday.value : this.birthday,
      gender: data.gender.present ? data.gender.value : this.gender,
      email: data.email.present ? data.email.value : this.email,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteMemberRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('ownerId: $ownerId, ')
          ..write('hiraganaFirstName: $hiraganaFirstName, ')
          ..write('hiraganaLastName: $hiraganaLastName, ')
          ..write('kanjiFirstName: $kanjiFirstName, ')
          ..write('kanjiLastName: $kanjiLastName, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('type: $type, ')
          ..write('birthday: $birthday, ')
          ..write('gender: $gender, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    accountId,
    ownerId,
    hiraganaFirstName,
    hiraganaLastName,
    kanjiFirstName,
    kanjiLastName,
    firstName,
    lastName,
    displayName,
    type,
    birthday,
    gender,
    email,
    phoneNumber,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteMemberRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.ownerId == this.ownerId &&
          other.hiraganaFirstName == this.hiraganaFirstName &&
          other.hiraganaLastName == this.hiraganaLastName &&
          other.kanjiFirstName == this.kanjiFirstName &&
          other.kanjiLastName == this.kanjiLastName &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.displayName == this.displayName &&
          other.type == this.type &&
          other.birthday == this.birthday &&
          other.gender == this.gender &&
          other.email == this.email &&
          other.phoneNumber == this.phoneNumber);
}

class MembersCompanion extends UpdateCompanion<SqliteMemberRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String?> accountId;
  final Value<String?> ownerId;
  final Value<String?> hiraganaFirstName;
  final Value<String?> hiraganaLastName;
  final Value<String?> kanjiFirstName;
  final Value<String?> kanjiLastName;
  final Value<String?> firstName;
  final Value<String?> lastName;
  final Value<String> displayName;
  final Value<String?> type;
  final Value<int?> birthday;
  final Value<String?> gender;
  final Value<String?> email;
  final Value<String?> phoneNumber;
  final Value<int> rowid;
  const MembersCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.hiraganaFirstName = const Value.absent(),
    this.hiraganaLastName = const Value.absent(),
    this.kanjiFirstName = const Value.absent(),
    this.kanjiLastName = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.type = const Value.absent(),
    this.birthday = const Value.absent(),
    this.gender = const Value.absent(),
    this.email = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    this.accountId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.hiraganaFirstName = const Value.absent(),
    this.hiraganaLastName = const Value.absent(),
    this.kanjiFirstName = const Value.absent(),
    this.kanjiLastName = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    required String displayName,
    this.type = const Value.absent(),
    this.birthday = const Value.absent(),
    this.gender = const Value.absent(),
    this.email = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<SqliteMemberRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? ownerId,
    Expression<String>? hiraganaFirstName,
    Expression<String>? hiraganaLastName,
    Expression<String>? kanjiFirstName,
    Expression<String>? kanjiLastName,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? displayName,
    Expression<String>? type,
    Expression<int>? birthday,
    Expression<String>? gender,
    Expression<String>? email,
    Expression<String>? phoneNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (ownerId != null) 'owner_id': ownerId,
      if (hiraganaFirstName != null) 'hiragana_first_name': hiraganaFirstName,
      if (hiraganaLastName != null) 'hiragana_last_name': hiraganaLastName,
      if (kanjiFirstName != null) 'kanji_first_name': kanjiFirstName,
      if (kanjiLastName != null) 'kanji_last_name': kanjiLastName,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (displayName != null) 'display_name': displayName,
      if (type != null) 'type': type,
      if (birthday != null) 'birthday': birthday,
      if (gender != null) 'gender': gender,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String?>? accountId,
    Value<String?>? ownerId,
    Value<String?>? hiraganaFirstName,
    Value<String?>? hiraganaLastName,
    Value<String?>? kanjiFirstName,
    Value<String?>? kanjiLastName,
    Value<String?>? firstName,
    Value<String?>? lastName,
    Value<String>? displayName,
    Value<String?>? type,
    Value<int?>? birthday,
    Value<String?>? gender,
    Value<String?>? email,
    Value<String?>? phoneNumber,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      ownerId: ownerId ?? this.ownerId,
      hiraganaFirstName: hiraganaFirstName ?? this.hiraganaFirstName,
      hiraganaLastName: hiraganaLastName ?? this.hiraganaLastName,
      kanjiFirstName: kanjiFirstName ?? this.kanjiFirstName,
      kanjiLastName: kanjiLastName ?? this.kanjiLastName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      type: type ?? this.type,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (hiraganaFirstName.present) {
      map['hiragana_first_name'] = Variable<String>(hiraganaFirstName.value);
    }
    if (hiraganaLastName.present) {
      map['hiragana_last_name'] = Variable<String>(hiraganaLastName.value);
    }
    if (kanjiFirstName.present) {
      map['kanji_first_name'] = Variable<String>(kanjiFirstName.value);
    }
    if (kanjiLastName.present) {
      map['kanji_last_name'] = Variable<String>(kanjiLastName.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (birthday.present) {
      map['birthday'] = Variable<int>(birthday.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('ownerId: $ownerId, ')
          ..write('hiraganaFirstName: $hiraganaFirstName, ')
          ..write('hiraganaLastName: $hiraganaLastName, ')
          ..write('kanjiFirstName: $kanjiFirstName, ')
          ..write('kanjiLastName: $kanjiLastName, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('type: $type, ')
          ..write('birthday: $birthday, ')
          ..write('gender: $gender, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Groups extends Table with TableInfo<Groups, SqliteGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Groups(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'#4CAF50\' CHECK (length(color) = 7 AND substr(color, 1, 1) = \'#\' AND substr(color, 2) NOT GLOB \'*[^0-9a-fA-F]*\')',
    defaultValue: const CustomExpression('\'#4CAF50\''),
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  late final GeneratedColumn<String> textColor = GeneratedColumn<String>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (text_color IS NULL OR(length(text_color) = 7 AND substr(text_color, 1, 1) = \'#\' AND substr(text_color, 2) NOT GLOB \'*[^0-9a-fA-F]*\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    ownerId,
    name,
    memo,
    color,
    textColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteGroupRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_color'],
      ),
    );
  }

  @override
  Groups createAlias(String alias) {
    return Groups(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteGroupRow extends DataClass implements Insertable<SqliteGroupRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String ownerId;
  final String name;
  final String? memo;
  final String color;
  final String? textColor;
  const SqliteGroupRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.ownerId,
    required this.name,
    this.memo,
    required this.color,
    this.textColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<String>(textColor);
    }
    return map;
  }

  GroupsCompanion toCompanion(bool nullToAbsent) {
    return GroupsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      ownerId: Value(ownerId),
      name: Value(name),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      color: Value(color),
      textColor: textColor == null && nullToAbsent
          ? const Value.absent()
          : Value(textColor),
    );
  }

  factory SqliteGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteGroupRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      name: serializer.fromJson<String>(json['name']),
      memo: serializer.fromJson<String?>(json['memo']),
      color: serializer.fromJson<String>(json['color']),
      textColor: serializer.fromJson<String?>(json['text_color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'name': serializer.toJson<String>(name),
      'memo': serializer.toJson<String?>(memo),
      'color': serializer.toJson<String>(color),
      'text_color': serializer.toJson<String?>(textColor),
    };
  }

  SqliteGroupRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? ownerId,
    String? name,
    Value<String?> memo = const Value.absent(),
    String? color,
    Value<String?> textColor = const Value.absent(),
  }) => SqliteGroupRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    name: name ?? this.name,
    memo: memo.present ? memo.value : this.memo,
    color: color ?? this.color,
    textColor: textColor.present ? textColor.value : this.textColor,
  );
  SqliteGroupRow copyWithCompanion(GroupsCompanion data) {
    return SqliteGroupRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      name: data.name.present ? data.name.value : this.name,
      memo: data.memo.present ? data.memo.value : this.memo,
      color: data.color.present ? data.color.value : this.color,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteGroupRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('memo: $memo, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    ownerId,
    name,
    memo,
    color,
    textColor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteGroupRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.name == this.name &&
          other.memo == this.memo &&
          other.color == this.color &&
          other.textColor == this.textColor);
}

class GroupsCompanion extends UpdateCompanion<SqliteGroupRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> name;
  final Value<String?> memo;
  final Value<String> color;
  final Value<String?> textColor;
  final Value<int> rowid;
  const GroupsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.name = const Value.absent(),
    this.memo = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String ownerId,
    required String name,
    this.memo = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       name = Value(name);
  static Insertable<SqliteGroupRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? name,
    Expression<String>? memo,
    Expression<String>? color,
    Expression<String>? textColor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (name != null) 'name': name,
      if (memo != null) 'memo': memo,
      if (color != null) 'color': color,
      if (textColor != null) 'text_color': textColor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? name,
    Value<String?>? memo,
    Value<String>? color,
    Value<String?>? textColor,
    Value<int>? rowid,
  }) {
    return GroupsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      memo: memo ?? this.memo,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<String>(textColor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('memo: $memo, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class GroupMembers extends Table
    with TableInfo<GroupMembers, SqliteGroupMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  GroupMembers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isAdministratorMeta = const VerificationMeta(
    'isAdministrator',
  );
  late final GeneratedColumn<int> isAdministrator = GeneratedColumn<int>(
    'is_administrator',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_administrator IN (0, 1))',
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'#2196F3\' CHECK (length(color) = 7 AND substr(color, 1, 1) = \'#\' AND substr(color, 2) NOT GLOB \'*[^0-9a-fA-F]*\')',
    defaultValue: const CustomExpression('\'#2196F3\''),
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  late final GeneratedColumn<String> textColor = GeneratedColumn<String>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (text_color IS NULL OR(length(text_color) = 7 AND substr(text_color, 1, 1) = \'#\' AND substr(text_color, 2) NOT GLOB \'*[^0-9a-fA-F]*\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    groupId,
    memberId,
    isAdministrator,
    orderIndex,
    color,
    textColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteGroupMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('is_administrator')) {
      context.handle(
        _isAdministratorMeta,
        isAdministrator.isAcceptableOrUnknown(
          data['is_administrator']!,
          _isAdministratorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isAdministratorMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, memberId};
  @override
  SqliteGroupMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteGroupMemberRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      isAdministrator: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_administrator'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_color'],
      ),
    );
  }

  @override
  GroupMembers createAlias(String alias) {
    return GroupMembers(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(group_id, member_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteGroupMemberRow extends DataClass
    implements Insertable<SqliteGroupMemberRow> {
  final int createdAt;
  final int updatedAt;
  final String groupId;
  final String memberId;
  final int isAdministrator;
  final int orderIndex;
  final String color;
  final String? textColor;
  const SqliteGroupMemberRow({
    required this.createdAt,
    required this.updatedAt,
    required this.groupId,
    required this.memberId,
    required this.isAdministrator,
    required this.orderIndex,
    required this.color,
    this.textColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['group_id'] = Variable<String>(groupId);
    map['member_id'] = Variable<String>(memberId);
    map['is_administrator'] = Variable<int>(isAdministrator);
    map['order_index'] = Variable<int>(orderIndex);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<String>(textColor);
    }
    return map;
  }

  GroupMembersCompanion toCompanion(bool nullToAbsent) {
    return GroupMembersCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      groupId: Value(groupId),
      memberId: Value(memberId),
      isAdministrator: Value(isAdministrator),
      orderIndex: Value(orderIndex),
      color: Value(color),
      textColor: textColor == null && nullToAbsent
          ? const Value.absent()
          : Value(textColor),
    );
  }

  factory SqliteGroupMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteGroupMemberRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      groupId: serializer.fromJson<String>(json['group_id']),
      memberId: serializer.fromJson<String>(json['member_id']),
      isAdministrator: serializer.fromJson<int>(json['is_administrator']),
      orderIndex: serializer.fromJson<int>(json['order_index']),
      color: serializer.fromJson<String>(json['color']),
      textColor: serializer.fromJson<String?>(json['text_color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'group_id': serializer.toJson<String>(groupId),
      'member_id': serializer.toJson<String>(memberId),
      'is_administrator': serializer.toJson<int>(isAdministrator),
      'order_index': serializer.toJson<int>(orderIndex),
      'color': serializer.toJson<String>(color),
      'text_color': serializer.toJson<String?>(textColor),
    };
  }

  SqliteGroupMemberRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? groupId,
    String? memberId,
    int? isAdministrator,
    int? orderIndex,
    String? color,
    Value<String?> textColor = const Value.absent(),
  }) => SqliteGroupMemberRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    isAdministrator: isAdministrator ?? this.isAdministrator,
    orderIndex: orderIndex ?? this.orderIndex,
    color: color ?? this.color,
    textColor: textColor.present ? textColor.value : this.textColor,
  );
  SqliteGroupMemberRow copyWithCompanion(GroupMembersCompanion data) {
    return SqliteGroupMemberRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      isAdministrator: data.isAdministrator.present
          ? data.isAdministrator.value
          : this.isAdministrator,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      color: data.color.present ? data.color.value : this.color,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteGroupMemberRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('isAdministrator: $isAdministrator, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    groupId,
    memberId,
    isAdministrator,
    orderIndex,
    color,
    textColor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteGroupMemberRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.groupId == this.groupId &&
          other.memberId == this.memberId &&
          other.isAdministrator == this.isAdministrator &&
          other.orderIndex == this.orderIndex &&
          other.color == this.color &&
          other.textColor == this.textColor);
}

class GroupMembersCompanion extends UpdateCompanion<SqliteGroupMemberRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> groupId;
  final Value<String> memberId;
  final Value<int> isAdministrator;
  final Value<int> orderIndex;
  final Value<String> color;
  final Value<String?> textColor;
  final Value<int> rowid;
  const GroupMembersCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.groupId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.isAdministrator = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupMembersCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String groupId,
    required String memberId,
    required int isAdministrator,
    required int orderIndex,
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       memberId = Value(memberId),
       isAdministrator = Value(isAdministrator),
       orderIndex = Value(orderIndex);
  static Insertable<SqliteGroupMemberRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? groupId,
    Expression<String>? memberId,
    Expression<int>? isAdministrator,
    Expression<int>? orderIndex,
    Expression<String>? color,
    Expression<String>? textColor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (groupId != null) 'group_id': groupId,
      if (memberId != null) 'member_id': memberId,
      if (isAdministrator != null) 'is_administrator': isAdministrator,
      if (orderIndex != null) 'order_index': orderIndex,
      if (color != null) 'color': color,
      if (textColor != null) 'text_color': textColor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupMembersCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? groupId,
    Value<String>? memberId,
    Value<int>? isAdministrator,
    Value<int>? orderIndex,
    Value<String>? color,
    Value<String?>? textColor,
    Value<int>? rowid,
  }) {
    return GroupMembersCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      isAdministrator: isAdministrator ?? this.isAdministrator,
      orderIndex: orderIndex ?? this.orderIndex,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (isAdministrator.present) {
      map['is_administrator'] = Variable<int>(isAdministrator.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<String>(textColor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupMembersCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('isAdministrator: $isAdministrator, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TripEntries extends Table
    with TableInfo<TripEntries, SqliteTripEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TripEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  late final GeneratedColumn<int> startDate = GeneratedColumn<int>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<int> endDate = GeneratedColumn<int>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    year,
    name,
    startDate,
    endDate,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteTripEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteTripEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteTripEntryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_date'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_date'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
    );
  }

  @override
  TripEntries createAlias(String alias) {
    return TripEntries(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteTripEntryRow extends DataClass
    implements Insertable<SqliteTripEntryRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final int year;
  final String? name;
  final int? startDate;
  final int? endDate;
  final String? memo;
  const SqliteTripEntryRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.year,
    this.name,
    this.startDate,
    this.endDate,
    this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['year'] = Variable<int>(year);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<int>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<int>(endDate);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    return map;
  }

  TripEntriesCompanion toCompanion(bool nullToAbsent) {
    return TripEntriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      year: Value(year),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
    );
  }

  factory SqliteTripEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteTripEntryRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      year: serializer.fromJson<int>(json['year']),
      name: serializer.fromJson<String?>(json['name']),
      startDate: serializer.fromJson<int?>(json['start_date']),
      endDate: serializer.fromJson<int?>(json['end_date']),
      memo: serializer.fromJson<String?>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'year': serializer.toJson<int>(year),
      'name': serializer.toJson<String?>(name),
      'start_date': serializer.toJson<int?>(startDate),
      'end_date': serializer.toJson<int?>(endDate),
      'memo': serializer.toJson<String?>(memo),
    };
  }

  SqliteTripEntryRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    int? year,
    Value<String?> name = const Value.absent(),
    Value<int?> startDate = const Value.absent(),
    Value<int?> endDate = const Value.absent(),
    Value<String?> memo = const Value.absent(),
  }) => SqliteTripEntryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    year: year ?? this.year,
    name: name.present ? name.value : this.name,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    memo: memo.present ? memo.value : this.memo,
  );
  SqliteTripEntryRow copyWithCompanion(TripEntriesCompanion data) {
    return SqliteTripEntryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      year: data.year.present ? data.year.value : this.year,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteTripEntryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('year: $year, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    year,
    name,
    startDate,
    endDate,
    memo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteTripEntryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.year == this.year &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.memo == this.memo);
}

class TripEntriesCompanion extends UpdateCompanion<SqliteTripEntryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<int> year;
  final Value<String?> name;
  final Value<int?> startDate;
  final Value<int?> endDate;
  final Value<String?> memo;
  final Value<int> rowid;
  const TripEntriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.year = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripEntriesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required int year,
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       year = Value(year);
  static Insertable<SqliteTripEntryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<int>? year,
    Expression<String>? name,
    Expression<int>? startDate,
    Expression<int>? endDate,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (year != null) 'year': year,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripEntriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<int>? year,
    Value<String?>? name,
    Value<int?>? startDate,
    Value<int?>? endDate,
    Value<String?>? memo,
    Value<int>? rowid,
  }) {
    return TripEntriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      year: year ?? this.year,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<int>(endDate.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripEntriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('year: $year, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tasks extends Table with TableInfo<Tasks, SqliteTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tasks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES trip_entries(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _parentTaskIdMeta = const VerificationMeta(
    'parentTaskId',
  );
  late final GeneratedColumn<String> parentTaskId = GeneratedColumn<String>(
    'parent_task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  late final GeneratedColumn<int> isCompleted = GeneratedColumn<int>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_completed IN (0, 1))',
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  late final GeneratedColumn<int> dueDate = GeneratedColumn<int>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _assignedMemberIdMeta = const VerificationMeta(
    'assignedMemberId',
  );
  late final GeneratedColumn<String> assignedMemberId = GeneratedColumn<String>(
    'assigned_member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    tripId,
    orderIndex,
    parentTaskId,
    name,
    isCompleted,
    dueDate,
    memo,
    assignedMemberId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('parent_task_id')) {
      context.handle(
        _parentTaskIdMeta,
        parentTaskId.isAcceptableOrUnknown(
          data['parent_task_id']!,
          _parentTaskIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isCompletedMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('assigned_member_id')) {
      context.handle(
        _assignedMemberIdMeta,
        assignedMemberId.isAcceptableOrUnknown(
          data['assigned_member_id']!,
          _assignedMemberIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, tripId},
  ];
  @override
  SqliteTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteTaskRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      parentTaskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_task_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_completed'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_date'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      assignedMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_member_id'],
      ),
    );
  }

  @override
  Tasks createAlias(String alias) {
    return Tasks(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, trip_id)',
    'FOREIGN KEY(parent_task_id, trip_id)REFERENCES tasks(id, trip_id)DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteTaskRow extends DataClass implements Insertable<SqliteTaskRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String tripId;
  final int orderIndex;
  final String? parentTaskId;
  final String name;
  final int isCompleted;
  final int? dueDate;
  final String? memo;
  final String? assignedMemberId;
  const SqliteTaskRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.tripId,
    required this.orderIndex,
    this.parentTaskId,
    required this.name,
    required this.isCompleted,
    this.dueDate,
    this.memo,
    this.assignedMemberId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || parentTaskId != null) {
      map['parent_task_id'] = Variable<String>(parentTaskId);
    }
    map['name'] = Variable<String>(name);
    map['is_completed'] = Variable<int>(isCompleted);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<int>(dueDate);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    if (!nullToAbsent || assignedMemberId != null) {
      map['assigned_member_id'] = Variable<String>(assignedMemberId);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      tripId: Value(tripId),
      orderIndex: Value(orderIndex),
      parentTaskId: parentTaskId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentTaskId),
      name: Value(name),
      isCompleted: Value(isCompleted),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      assignedMemberId: assignedMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedMemberId),
    );
  }

  factory SqliteTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteTaskRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['trip_id']),
      orderIndex: serializer.fromJson<int>(json['order_index']),
      parentTaskId: serializer.fromJson<String?>(json['parent_task_id']),
      name: serializer.fromJson<String>(json['name']),
      isCompleted: serializer.fromJson<int>(json['is_completed']),
      dueDate: serializer.fromJson<int?>(json['due_date']),
      memo: serializer.fromJson<String?>(json['memo']),
      assignedMemberId: serializer.fromJson<String?>(
        json['assigned_member_id'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'trip_id': serializer.toJson<String>(tripId),
      'order_index': serializer.toJson<int>(orderIndex),
      'parent_task_id': serializer.toJson<String?>(parentTaskId),
      'name': serializer.toJson<String>(name),
      'is_completed': serializer.toJson<int>(isCompleted),
      'due_date': serializer.toJson<int?>(dueDate),
      'memo': serializer.toJson<String?>(memo),
      'assigned_member_id': serializer.toJson<String?>(assignedMemberId),
    };
  }

  SqliteTaskRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? tripId,
    int? orderIndex,
    Value<String?> parentTaskId = const Value.absent(),
    String? name,
    int? isCompleted,
    Value<int?> dueDate = const Value.absent(),
    Value<String?> memo = const Value.absent(),
    Value<String?> assignedMemberId = const Value.absent(),
  }) => SqliteTaskRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    orderIndex: orderIndex ?? this.orderIndex,
    parentTaskId: parentTaskId.present ? parentTaskId.value : this.parentTaskId,
    name: name ?? this.name,
    isCompleted: isCompleted ?? this.isCompleted,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    memo: memo.present ? memo.value : this.memo,
    assignedMemberId: assignedMemberId.present
        ? assignedMemberId.value
        : this.assignedMemberId,
  );
  SqliteTaskRow copyWithCompanion(TasksCompanion data) {
    return SqliteTaskRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      parentTaskId: data.parentTaskId.present
          ? data.parentTaskId.value
          : this.parentTaskId,
      name: data.name.present ? data.name.value : this.name,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      memo: data.memo.present ? data.memo.value : this.memo,
      assignedMemberId: data.assignedMemberId.present
          ? data.assignedMemberId.value
          : this.assignedMemberId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteTaskRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('name: $name, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dueDate: $dueDate, ')
          ..write('memo: $memo, ')
          ..write('assignedMemberId: $assignedMemberId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    tripId,
    orderIndex,
    parentTaskId,
    name,
    isCompleted,
    dueDate,
    memo,
    assignedMemberId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteTaskRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.orderIndex == this.orderIndex &&
          other.parentTaskId == this.parentTaskId &&
          other.name == this.name &&
          other.isCompleted == this.isCompleted &&
          other.dueDate == this.dueDate &&
          other.memo == this.memo &&
          other.assignedMemberId == this.assignedMemberId);
}

class TasksCompanion extends UpdateCompanion<SqliteTaskRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> tripId;
  final Value<int> orderIndex;
  final Value<String?> parentTaskId;
  final Value<String> name;
  final Value<int> isCompleted;
  final Value<int?> dueDate;
  final Value<String?> memo;
  final Value<String?> assignedMemberId;
  final Value<int> rowid;
  const TasksCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.parentTaskId = const Value.absent(),
    this.name = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.memo = const Value.absent(),
    this.assignedMemberId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String tripId,
    required int orderIndex,
    this.parentTaskId = const Value.absent(),
    required String name,
    required int isCompleted,
    this.dueDate = const Value.absent(),
    this.memo = const Value.absent(),
    this.assignedMemberId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       orderIndex = Value(orderIndex),
       name = Value(name),
       isCompleted = Value(isCompleted);
  static Insertable<SqliteTaskRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<int>? orderIndex,
    Expression<String>? parentTaskId,
    Expression<String>? name,
    Expression<int>? isCompleted,
    Expression<int>? dueDate,
    Expression<String>? memo,
    Expression<String>? assignedMemberId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      if (name != null) 'name': name,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (dueDate != null) 'due_date': dueDate,
      if (memo != null) 'memo': memo,
      if (assignedMemberId != null) 'assigned_member_id': assignedMemberId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? tripId,
    Value<int>? orderIndex,
    Value<String?>? parentTaskId,
    Value<String>? name,
    Value<int>? isCompleted,
    Value<int?>? dueDate,
    Value<String?>? memo,
    Value<String?>? assignedMemberId,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      orderIndex: orderIndex ?? this.orderIndex,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      name: name ?? this.name,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      memo: memo ?? this.memo,
      assignedMemberId: assignedMemberId ?? this.assignedMemberId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (parentTaskId.present) {
      map['parent_task_id'] = Variable<String>(parentTaskId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<int>(isCompleted.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<int>(dueDate.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (assignedMemberId.present) {
      map['assigned_member_id'] = Variable<String>(assignedMemberId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentTaskId: $parentTaskId, ')
          ..write('name: $name, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dueDate: $dueDate, ')
          ..write('memo: $memo, ')
          ..write('assignedMemberId: $assignedMemberId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ItineraryItems extends Table
    with TableInfo<ItineraryItems, SqliteItineraryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryItems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES trip_entries(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _startTimeZoneMeta = const VerificationMeta(
    'startTimeZone',
  );
  late final GeneratedColumn<String> startTimeZone = GeneratedColumn<String>(
    'start_time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endTimeZoneMeta = const VerificationMeta(
    'endTimeZone',
  );
  late final GeneratedColumn<String> endTimeZone = GeneratedColumn<String>(
    'end_time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _startDateTimeMeta = const VerificationMeta(
    'startDateTime',
  );
  late final GeneratedColumn<int> startDateTime = GeneratedColumn<int>(
    'start_date_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endDateTimeMeta = const VerificationMeta(
    'endDateTime',
  );
  late final GeneratedColumn<int> endDateTime = GeneratedColumn<int>(
    'end_date_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    tripId,
    name,
    startTimeZone,
    endTimeZone,
    startDateTime,
    endDateTime,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteItineraryItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_time_zone')) {
      context.handle(
        _startTimeZoneMeta,
        startTimeZone.isAcceptableOrUnknown(
          data['start_time_zone']!,
          _startTimeZoneMeta,
        ),
      );
    }
    if (data.containsKey('end_time_zone')) {
      context.handle(
        _endTimeZoneMeta,
        endTimeZone.isAcceptableOrUnknown(
          data['end_time_zone']!,
          _endTimeZoneMeta,
        ),
      );
    }
    if (data.containsKey('start_date_time')) {
      context.handle(
        _startDateTimeMeta,
        startDateTime.isAcceptableOrUnknown(
          data['start_date_time']!,
          _startDateTimeMeta,
        ),
      );
    }
    if (data.containsKey('end_date_time')) {
      context.handle(
        _endDateTimeMeta,
        endDateTime.isAcceptableOrUnknown(
          data['end_date_time']!,
          _endDateTimeMeta,
        ),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteItineraryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteItineraryItemRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time_zone'],
      ),
      endTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time_zone'],
      ),
      startDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_date_time'],
      ),
      endDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_date_time'],
      ),
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
    );
  }

  @override
  ItineraryItems createAlias(String alias) {
    return ItineraryItems(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteItineraryItemRow extends DataClass
    implements Insertable<SqliteItineraryItemRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String tripId;
  final String name;
  final String? startTimeZone;
  final String? endTimeZone;
  final int? startDateTime;
  final int? endDateTime;
  final String? memo;
  const SqliteItineraryItemRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.tripId,
    required this.name,
    this.startTimeZone,
    this.endTimeZone,
    this.startDateTime,
    this.endDateTime,
    this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || startTimeZone != null) {
      map['start_time_zone'] = Variable<String>(startTimeZone);
    }
    if (!nullToAbsent || endTimeZone != null) {
      map['end_time_zone'] = Variable<String>(endTimeZone);
    }
    if (!nullToAbsent || startDateTime != null) {
      map['start_date_time'] = Variable<int>(startDateTime);
    }
    if (!nullToAbsent || endDateTime != null) {
      map['end_date_time'] = Variable<int>(endDateTime);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    return map;
  }

  ItineraryItemsCompanion toCompanion(bool nullToAbsent) {
    return ItineraryItemsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      tripId: Value(tripId),
      name: Value(name),
      startTimeZone: startTimeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(startTimeZone),
      endTimeZone: endTimeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(endTimeZone),
      startDateTime: startDateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startDateTime),
      endDateTime: endDateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endDateTime),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
    );
  }

  factory SqliteItineraryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteItineraryItemRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['trip_id']),
      name: serializer.fromJson<String>(json['name']),
      startTimeZone: serializer.fromJson<String?>(json['start_time_zone']),
      endTimeZone: serializer.fromJson<String?>(json['end_time_zone']),
      startDateTime: serializer.fromJson<int?>(json['start_date_time']),
      endDateTime: serializer.fromJson<int?>(json['end_date_time']),
      memo: serializer.fromJson<String?>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'trip_id': serializer.toJson<String>(tripId),
      'name': serializer.toJson<String>(name),
      'start_time_zone': serializer.toJson<String?>(startTimeZone),
      'end_time_zone': serializer.toJson<String?>(endTimeZone),
      'start_date_time': serializer.toJson<int?>(startDateTime),
      'end_date_time': serializer.toJson<int?>(endDateTime),
      'memo': serializer.toJson<String?>(memo),
    };
  }

  SqliteItineraryItemRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? tripId,
    String? name,
    Value<String?> startTimeZone = const Value.absent(),
    Value<String?> endTimeZone = const Value.absent(),
    Value<int?> startDateTime = const Value.absent(),
    Value<int?> endDateTime = const Value.absent(),
    Value<String?> memo = const Value.absent(),
  }) => SqliteItineraryItemRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    name: name ?? this.name,
    startTimeZone: startTimeZone.present
        ? startTimeZone.value
        : this.startTimeZone,
    endTimeZone: endTimeZone.present ? endTimeZone.value : this.endTimeZone,
    startDateTime: startDateTime.present
        ? startDateTime.value
        : this.startDateTime,
    endDateTime: endDateTime.present ? endDateTime.value : this.endDateTime,
    memo: memo.present ? memo.value : this.memo,
  );
  SqliteItineraryItemRow copyWithCompanion(ItineraryItemsCompanion data) {
    return SqliteItineraryItemRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      name: data.name.present ? data.name.value : this.name,
      startTimeZone: data.startTimeZone.present
          ? data.startTimeZone.value
          : this.startTimeZone,
      endTimeZone: data.endTimeZone.present
          ? data.endTimeZone.value
          : this.endTimeZone,
      startDateTime: data.startDateTime.present
          ? data.startDateTime.value
          : this.startDateTime,
      endDateTime: data.endDateTime.present
          ? data.endDateTime.value
          : this.endDateTime,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteItineraryItemRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('name: $name, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('startDateTime: $startDateTime, ')
          ..write('endDateTime: $endDateTime, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    tripId,
    name,
    startTimeZone,
    endTimeZone,
    startDateTime,
    endDateTime,
    memo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteItineraryItemRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.name == this.name &&
          other.startTimeZone == this.startTimeZone &&
          other.endTimeZone == this.endTimeZone &&
          other.startDateTime == this.startDateTime &&
          other.endDateTime == this.endDateTime &&
          other.memo == this.memo);
}

class ItineraryItemsCompanion extends UpdateCompanion<SqliteItineraryItemRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> name;
  final Value<String?> startTimeZone;
  final Value<String?> endTimeZone;
  final Value<int?> startDateTime;
  final Value<int?> endDateTime;
  final Value<String?> memo;
  final Value<int> rowid;
  const ItineraryItemsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.name = const Value.absent(),
    this.startTimeZone = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.startDateTime = const Value.absent(),
    this.endDateTime = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryItemsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String tripId,
    required String name,
    this.startTimeZone = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.startDateTime = const Value.absent(),
    this.endDateTime = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       name = Value(name);
  static Insertable<SqliteItineraryItemRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? name,
    Expression<String>? startTimeZone,
    Expression<String>? endTimeZone,
    Expression<int>? startDateTime,
    Expression<int>? endDateTime,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (name != null) 'name': name,
      if (startTimeZone != null) 'start_time_zone': startTimeZone,
      if (endTimeZone != null) 'end_time_zone': endTimeZone,
      if (startDateTime != null) 'start_date_time': startDateTime,
      if (endDateTime != null) 'end_date_time': endDateTime,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryItemsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? name,
    Value<String?>? startTimeZone,
    Value<String?>? endTimeZone,
    Value<int?>? startDateTime,
    Value<int?>? endDateTime,
    Value<String?>? memo,
    Value<int>? rowid,
  }) {
    return ItineraryItemsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      startTimeZone: startTimeZone ?? this.startTimeZone,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startTimeZone.present) {
      map['start_time_zone'] = Variable<String>(startTimeZone.value);
    }
    if (endTimeZone.present) {
      map['end_time_zone'] = Variable<String>(endTimeZone.value);
    }
    if (startDateTime.present) {
      map['start_date_time'] = Variable<int>(startDateTime.value);
    }
    if (endDateTime.present) {
      map['end_date_time'] = Variable<int>(endDateTime.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryItemsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('name: $name, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('startDateTime: $startDateTime, ')
          ..write('endDateTime: $endDateTime, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MemberEvents extends Table
    with TableInfo<MemberEvents, SqliteMemberEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MemberEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    memberId,
    year,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteMemberEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    } else if (isInserting) {
      context.missing(_memoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, memberId, year},
  ];
  @override
  SqliteMemberEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteMemberEventRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      )!,
    );
  }

  @override
  MemberEvents createAlias(String alias) {
    return MemberEvents(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(group_id, member_id, year)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteMemberEventRow extends DataClass
    implements Insertable<SqliteMemberEventRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String memberId;
  final int year;
  final String memo;
  const SqliteMemberEventRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.year,
    required this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['member_id'] = Variable<String>(memberId);
    map['year'] = Variable<int>(year);
    map['memo'] = Variable<String>(memo);
    return map;
  }

  MemberEventsCompanion toCompanion(bool nullToAbsent) {
    return MemberEventsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      memberId: Value(memberId),
      year: Value(year),
      memo: Value(memo),
    );
  }

  factory SqliteMemberEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteMemberEventRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      memberId: serializer.fromJson<String>(json['member_id']),
      year: serializer.fromJson<int>(json['year']),
      memo: serializer.fromJson<String>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'member_id': serializer.toJson<String>(memberId),
      'year': serializer.toJson<int>(year),
      'memo': serializer.toJson<String>(memo),
    };
  }

  SqliteMemberEventRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? memberId,
    int? year,
    String? memo,
  }) => SqliteMemberEventRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    year: year ?? this.year,
    memo: memo ?? this.memo,
  );
  SqliteMemberEventRow copyWithCompanion(MemberEventsCompanion data) {
    return SqliteMemberEventRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      year: data.year.present ? data.year.value : this.year,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteMemberEventRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('year: $year, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, id, groupId, memberId, year, memo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteMemberEventRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.memberId == this.memberId &&
          other.year == this.year &&
          other.memo == this.memo);
}

class MemberEventsCompanion extends UpdateCompanion<SqliteMemberEventRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> memberId;
  final Value<int> year;
  final Value<String> memo;
  final Value<int> rowid;
  const MemberEventsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.year = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemberEventsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String memberId,
    required int year,
    required String memo,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       memberId = Value(memberId),
       year = Value(year),
       memo = Value(memo);
  static Insertable<SqliteMemberEventRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? memberId,
    Expression<int>? year,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (memberId != null) 'member_id': memberId,
      if (year != null) 'year': year,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemberEventsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? memberId,
    Value<int>? year,
    Value<String>? memo,
    Value<int>? rowid,
  }) {
    return MemberEventsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      memberId: memberId ?? this.memberId,
      year: year ?? this.year,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberEventsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('memberId: $memberId, ')
          ..write('year: $year, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class GroupEvents extends Table
    with TableInfo<GroupEvents, SqliteGroupEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  GroupEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    year,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteGroupEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    } else if (isInserting) {
      context.missing(_memoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteGroupEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteGroupEventRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      )!,
    );
  }

  @override
  GroupEvents createAlias(String alias) {
    return GroupEvents(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteGroupEventRow extends DataClass
    implements Insertable<SqliteGroupEventRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final int year;
  final String memo;
  const SqliteGroupEventRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.year,
    required this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['year'] = Variable<int>(year);
    map['memo'] = Variable<String>(memo);
    return map;
  }

  GroupEventsCompanion toCompanion(bool nullToAbsent) {
    return GroupEventsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      year: Value(year),
      memo: Value(memo),
    );
  }

  factory SqliteGroupEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteGroupEventRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      year: serializer.fromJson<int>(json['year']),
      memo: serializer.fromJson<String>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'year': serializer.toJson<int>(year),
      'memo': serializer.toJson<String>(memo),
    };
  }

  SqliteGroupEventRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    int? year,
    String? memo,
  }) => SqliteGroupEventRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    year: year ?? this.year,
    memo: memo ?? this.memo,
  );
  SqliteGroupEventRow copyWithCompanion(GroupEventsCompanion data) {
    return SqliteGroupEventRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      year: data.year.present ? data.year.value : this.year,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteGroupEventRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('year: $year, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, id, groupId, year, memo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteGroupEventRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.year == this.year &&
          other.memo == this.memo);
}

class GroupEventsCompanion extends UpdateCompanion<SqliteGroupEventRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<int> year;
  final Value<String> memo;
  final Value<int> rowid;
  const GroupEventsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.year = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupEventsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required int year,
    required String memo,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       year = Value(year),
       memo = Value(memo);
  static Insertable<SqliteGroupEventRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<int>? year,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (year != null) 'year': year,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupEventsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<int>? year,
    Value<String>? memo,
    Value<int>? rowid,
  }) {
    return GroupEventsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      year: year ?? this.year,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupEventsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('year: $year, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DvcPointContracts extends Table
    with TableInfo<DvcPointContracts, SqliteDvcPointContractRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DvcPointContracts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contractNameMeta = const VerificationMeta(
    'contractName',
  );
  late final GeneratedColumn<String> contractName = GeneratedColumn<String>(
    'contract_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contractStartYearMonthMeta =
      const VerificationMeta('contractStartYearMonth');
  late final GeneratedColumn<int> contractStartYearMonth = GeneratedColumn<int>(
    'contract_start_year_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contractEndYearMonthMeta =
      const VerificationMeta('contractEndYearMonth');
  late final GeneratedColumn<int> contractEndYearMonth = GeneratedColumn<int>(
    'contract_end_year_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _useYearStartMonthMeta = const VerificationMeta(
    'useYearStartMonth',
  );
  late final GeneratedColumn<int> useYearStartMonth = GeneratedColumn<int>(
    'use_year_start_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _annualPointMeta = const VerificationMeta(
    'annualPoint',
  );
  late final GeneratedColumn<int> annualPoint = GeneratedColumn<int>(
    'annual_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    contractName,
    contractStartYearMonth,
    contractEndYearMonth,
    useYearStartMonth,
    annualPoint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dvc_point_contracts';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteDvcPointContractRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('contract_name')) {
      context.handle(
        _contractNameMeta,
        contractName.isAcceptableOrUnknown(
          data['contract_name']!,
          _contractNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractNameMeta);
    }
    if (data.containsKey('contract_start_year_month')) {
      context.handle(
        _contractStartYearMonthMeta,
        contractStartYearMonth.isAcceptableOrUnknown(
          data['contract_start_year_month']!,
          _contractStartYearMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractStartYearMonthMeta);
    }
    if (data.containsKey('contract_end_year_month')) {
      context.handle(
        _contractEndYearMonthMeta,
        contractEndYearMonth.isAcceptableOrUnknown(
          data['contract_end_year_month']!,
          _contractEndYearMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contractEndYearMonthMeta);
    }
    if (data.containsKey('use_year_start_month')) {
      context.handle(
        _useYearStartMonthMeta,
        useYearStartMonth.isAcceptableOrUnknown(
          data['use_year_start_month']!,
          _useYearStartMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_useYearStartMonthMeta);
    }
    if (data.containsKey('annual_point')) {
      context.handle(
        _annualPointMeta,
        annualPoint.isAcceptableOrUnknown(
          data['annual_point']!,
          _annualPointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_annualPointMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteDvcPointContractRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteDvcPointContractRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      contractName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_name'],
      )!,
      contractStartYearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contract_start_year_month'],
      )!,
      contractEndYearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contract_end_year_month'],
      )!,
      useYearStartMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_year_start_month'],
      )!,
      annualPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annual_point'],
      )!,
    );
  }

  @override
  DvcPointContracts createAlias(String alias) {
    return DvcPointContracts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteDvcPointContractRow extends DataClass
    implements Insertable<SqliteDvcPointContractRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String contractName;
  final int contractStartYearMonth;
  final int contractEndYearMonth;
  final int useYearStartMonth;
  final int annualPoint;
  const SqliteDvcPointContractRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.contractName,
    required this.contractStartYearMonth,
    required this.contractEndYearMonth,
    required this.useYearStartMonth,
    required this.annualPoint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['contract_name'] = Variable<String>(contractName);
    map['contract_start_year_month'] = Variable<int>(contractStartYearMonth);
    map['contract_end_year_month'] = Variable<int>(contractEndYearMonth);
    map['use_year_start_month'] = Variable<int>(useYearStartMonth);
    map['annual_point'] = Variable<int>(annualPoint);
    return map;
  }

  DvcPointContractsCompanion toCompanion(bool nullToAbsent) {
    return DvcPointContractsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      contractName: Value(contractName),
      contractStartYearMonth: Value(contractStartYearMonth),
      contractEndYearMonth: Value(contractEndYearMonth),
      useYearStartMonth: Value(useYearStartMonth),
      annualPoint: Value(annualPoint),
    );
  }

  factory SqliteDvcPointContractRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteDvcPointContractRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      contractName: serializer.fromJson<String>(json['contract_name']),
      contractStartYearMonth: serializer.fromJson<int>(
        json['contract_start_year_month'],
      ),
      contractEndYearMonth: serializer.fromJson<int>(
        json['contract_end_year_month'],
      ),
      useYearStartMonth: serializer.fromJson<int>(json['use_year_start_month']),
      annualPoint: serializer.fromJson<int>(json['annual_point']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'contract_name': serializer.toJson<String>(contractName),
      'contract_start_year_month': serializer.toJson<int>(
        contractStartYearMonth,
      ),
      'contract_end_year_month': serializer.toJson<int>(contractEndYearMonth),
      'use_year_start_month': serializer.toJson<int>(useYearStartMonth),
      'annual_point': serializer.toJson<int>(annualPoint),
    };
  }

  SqliteDvcPointContractRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? contractName,
    int? contractStartYearMonth,
    int? contractEndYearMonth,
    int? useYearStartMonth,
    int? annualPoint,
  }) => SqliteDvcPointContractRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    contractName: contractName ?? this.contractName,
    contractStartYearMonth:
        contractStartYearMonth ?? this.contractStartYearMonth,
    contractEndYearMonth: contractEndYearMonth ?? this.contractEndYearMonth,
    useYearStartMonth: useYearStartMonth ?? this.useYearStartMonth,
    annualPoint: annualPoint ?? this.annualPoint,
  );
  SqliteDvcPointContractRow copyWithCompanion(DvcPointContractsCompanion data) {
    return SqliteDvcPointContractRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      contractName: data.contractName.present
          ? data.contractName.value
          : this.contractName,
      contractStartYearMonth: data.contractStartYearMonth.present
          ? data.contractStartYearMonth.value
          : this.contractStartYearMonth,
      contractEndYearMonth: data.contractEndYearMonth.present
          ? data.contractEndYearMonth.value
          : this.contractEndYearMonth,
      useYearStartMonth: data.useYearStartMonth.present
          ? data.useYearStartMonth.value
          : this.useYearStartMonth,
      annualPoint: data.annualPoint.present
          ? data.annualPoint.value
          : this.annualPoint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteDvcPointContractRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractName: $contractName, ')
          ..write('contractStartYearMonth: $contractStartYearMonth, ')
          ..write('contractEndYearMonth: $contractEndYearMonth, ')
          ..write('useYearStartMonth: $useYearStartMonth, ')
          ..write('annualPoint: $annualPoint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    contractName,
    contractStartYearMonth,
    contractEndYearMonth,
    useYearStartMonth,
    annualPoint,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteDvcPointContractRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.contractName == this.contractName &&
          other.contractStartYearMonth == this.contractStartYearMonth &&
          other.contractEndYearMonth == this.contractEndYearMonth &&
          other.useYearStartMonth == this.useYearStartMonth &&
          other.annualPoint == this.annualPoint);
}

class DvcPointContractsCompanion
    extends UpdateCompanion<SqliteDvcPointContractRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> contractName;
  final Value<int> contractStartYearMonth;
  final Value<int> contractEndYearMonth;
  final Value<int> useYearStartMonth;
  final Value<int> annualPoint;
  final Value<int> rowid;
  const DvcPointContractsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.contractName = const Value.absent(),
    this.contractStartYearMonth = const Value.absent(),
    this.contractEndYearMonth = const Value.absent(),
    this.useYearStartMonth = const Value.absent(),
    this.annualPoint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DvcPointContractsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String contractName,
    required int contractStartYearMonth,
    required int contractEndYearMonth,
    required int useYearStartMonth,
    required int annualPoint,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       contractName = Value(contractName),
       contractStartYearMonth = Value(contractStartYearMonth),
       contractEndYearMonth = Value(contractEndYearMonth),
       useYearStartMonth = Value(useYearStartMonth),
       annualPoint = Value(annualPoint);
  static Insertable<SqliteDvcPointContractRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? contractName,
    Expression<int>? contractStartYearMonth,
    Expression<int>? contractEndYearMonth,
    Expression<int>? useYearStartMonth,
    Expression<int>? annualPoint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (contractName != null) 'contract_name': contractName,
      if (contractStartYearMonth != null)
        'contract_start_year_month': contractStartYearMonth,
      if (contractEndYearMonth != null)
        'contract_end_year_month': contractEndYearMonth,
      if (useYearStartMonth != null) 'use_year_start_month': useYearStartMonth,
      if (annualPoint != null) 'annual_point': annualPoint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DvcPointContractsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? contractName,
    Value<int>? contractStartYearMonth,
    Value<int>? contractEndYearMonth,
    Value<int>? useYearStartMonth,
    Value<int>? annualPoint,
    Value<int>? rowid,
  }) {
    return DvcPointContractsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      contractName: contractName ?? this.contractName,
      contractStartYearMonth:
          contractStartYearMonth ?? this.contractStartYearMonth,
      contractEndYearMonth: contractEndYearMonth ?? this.contractEndYearMonth,
      useYearStartMonth: useYearStartMonth ?? this.useYearStartMonth,
      annualPoint: annualPoint ?? this.annualPoint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (contractName.present) {
      map['contract_name'] = Variable<String>(contractName.value);
    }
    if (contractStartYearMonth.present) {
      map['contract_start_year_month'] = Variable<int>(
        contractStartYearMonth.value,
      );
    }
    if (contractEndYearMonth.present) {
      map['contract_end_year_month'] = Variable<int>(
        contractEndYearMonth.value,
      );
    }
    if (useYearStartMonth.present) {
      map['use_year_start_month'] = Variable<int>(useYearStartMonth.value);
    }
    if (annualPoint.present) {
      map['annual_point'] = Variable<int>(annualPoint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DvcPointContractsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractName: $contractName, ')
          ..write('contractStartYearMonth: $contractStartYearMonth, ')
          ..write('contractEndYearMonth: $contractEndYearMonth, ')
          ..write('useYearStartMonth: $useYearStartMonth, ')
          ..write('annualPoint: $annualPoint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DvcLimitedPoints extends Table
    with TableInfo<DvcLimitedPoints, SqliteDvcLimitedPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DvcLimitedPoints(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contractIdMeta = const VerificationMeta(
    'contractId',
  );
  late final GeneratedColumn<String> contractId = GeneratedColumn<String>(
    'contract_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES dvc_point_contracts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _startYearMonthMeta = const VerificationMeta(
    'startYearMonth',
  );
  late final GeneratedColumn<int> startYearMonth = GeneratedColumn<int>(
    'start_year_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _endYearMonthMeta = const VerificationMeta(
    'endYearMonth',
  );
  late final GeneratedColumn<int> endYearMonth = GeneratedColumn<int>(
    'end_year_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pointMeta = const VerificationMeta('point');
  late final GeneratedColumn<int> point = GeneratedColumn<int>(
    'point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    contractId,
    startYearMonth,
    endYearMonth,
    point,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dvc_limited_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteDvcLimitedPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('contract_id')) {
      context.handle(
        _contractIdMeta,
        contractId.isAcceptableOrUnknown(data['contract_id']!, _contractIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contractIdMeta);
    }
    if (data.containsKey('start_year_month')) {
      context.handle(
        _startYearMonthMeta,
        startYearMonth.isAcceptableOrUnknown(
          data['start_year_month']!,
          _startYearMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startYearMonthMeta);
    }
    if (data.containsKey('end_year_month')) {
      context.handle(
        _endYearMonthMeta,
        endYearMonth.isAcceptableOrUnknown(
          data['end_year_month']!,
          _endYearMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endYearMonthMeta);
    }
    if (data.containsKey('point')) {
      context.handle(
        _pointMeta,
        point.isAcceptableOrUnknown(data['point']!, _pointMeta),
      );
    } else if (isInserting) {
      context.missing(_pointMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteDvcLimitedPointRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteDvcLimitedPointRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      contractId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_id'],
      )!,
      startYearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_year_month'],
      )!,
      endYearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_year_month'],
      )!,
      point: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}point'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
    );
  }

  @override
  DvcLimitedPoints createAlias(String alias) {
    return DvcLimitedPoints(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteDvcLimitedPointRow extends DataClass
    implements Insertable<SqliteDvcLimitedPointRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String contractId;
  final int startYearMonth;
  final int endYearMonth;
  final int point;
  final String? memo;
  const SqliteDvcLimitedPointRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.contractId,
    required this.startYearMonth,
    required this.endYearMonth,
    required this.point,
    this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['contract_id'] = Variable<String>(contractId);
    map['start_year_month'] = Variable<int>(startYearMonth);
    map['end_year_month'] = Variable<int>(endYearMonth);
    map['point'] = Variable<int>(point);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    return map;
  }

  DvcLimitedPointsCompanion toCompanion(bool nullToAbsent) {
    return DvcLimitedPointsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      contractId: Value(contractId),
      startYearMonth: Value(startYearMonth),
      endYearMonth: Value(endYearMonth),
      point: Value(point),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
    );
  }

  factory SqliteDvcLimitedPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteDvcLimitedPointRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      contractId: serializer.fromJson<String>(json['contract_id']),
      startYearMonth: serializer.fromJson<int>(json['start_year_month']),
      endYearMonth: serializer.fromJson<int>(json['end_year_month']),
      point: serializer.fromJson<int>(json['point']),
      memo: serializer.fromJson<String?>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'contract_id': serializer.toJson<String>(contractId),
      'start_year_month': serializer.toJson<int>(startYearMonth),
      'end_year_month': serializer.toJson<int>(endYearMonth),
      'point': serializer.toJson<int>(point),
      'memo': serializer.toJson<String?>(memo),
    };
  }

  SqliteDvcLimitedPointRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? contractId,
    int? startYearMonth,
    int? endYearMonth,
    int? point,
    Value<String?> memo = const Value.absent(),
  }) => SqliteDvcLimitedPointRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    contractId: contractId ?? this.contractId,
    startYearMonth: startYearMonth ?? this.startYearMonth,
    endYearMonth: endYearMonth ?? this.endYearMonth,
    point: point ?? this.point,
    memo: memo.present ? memo.value : this.memo,
  );
  SqliteDvcLimitedPointRow copyWithCompanion(DvcLimitedPointsCompanion data) {
    return SqliteDvcLimitedPointRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      contractId: data.contractId.present
          ? data.contractId.value
          : this.contractId,
      startYearMonth: data.startYearMonth.present
          ? data.startYearMonth.value
          : this.startYearMonth,
      endYearMonth: data.endYearMonth.present
          ? data.endYearMonth.value
          : this.endYearMonth,
      point: data.point.present ? data.point.value : this.point,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteDvcLimitedPointRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractId: $contractId, ')
          ..write('startYearMonth: $startYearMonth, ')
          ..write('endYearMonth: $endYearMonth, ')
          ..write('point: $point, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    contractId,
    startYearMonth,
    endYearMonth,
    point,
    memo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteDvcLimitedPointRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.contractId == this.contractId &&
          other.startYearMonth == this.startYearMonth &&
          other.endYearMonth == this.endYearMonth &&
          other.point == this.point &&
          other.memo == this.memo);
}

class DvcLimitedPointsCompanion
    extends UpdateCompanion<SqliteDvcLimitedPointRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> contractId;
  final Value<int> startYearMonth;
  final Value<int> endYearMonth;
  final Value<int> point;
  final Value<String?> memo;
  final Value<int> rowid;
  const DvcLimitedPointsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.contractId = const Value.absent(),
    this.startYearMonth = const Value.absent(),
    this.endYearMonth = const Value.absent(),
    this.point = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DvcLimitedPointsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String contractId,
    required int startYearMonth,
    required int endYearMonth,
    required int point,
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       contractId = Value(contractId),
       startYearMonth = Value(startYearMonth),
       endYearMonth = Value(endYearMonth),
       point = Value(point);
  static Insertable<SqliteDvcLimitedPointRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? contractId,
    Expression<int>? startYearMonth,
    Expression<int>? endYearMonth,
    Expression<int>? point,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (contractId != null) 'contract_id': contractId,
      if (startYearMonth != null) 'start_year_month': startYearMonth,
      if (endYearMonth != null) 'end_year_month': endYearMonth,
      if (point != null) 'point': point,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DvcLimitedPointsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? contractId,
    Value<int>? startYearMonth,
    Value<int>? endYearMonth,
    Value<int>? point,
    Value<String?>? memo,
    Value<int>? rowid,
  }) {
    return DvcLimitedPointsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      contractId: contractId ?? this.contractId,
      startYearMonth: startYearMonth ?? this.startYearMonth,
      endYearMonth: endYearMonth ?? this.endYearMonth,
      point: point ?? this.point,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (contractId.present) {
      map['contract_id'] = Variable<String>(contractId.value);
    }
    if (startYearMonth.present) {
      map['start_year_month'] = Variable<int>(startYearMonth.value);
    }
    if (endYearMonth.present) {
      map['end_year_month'] = Variable<int>(endYearMonth.value);
    }
    if (point.present) {
      map['point'] = Variable<int>(point.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DvcLimitedPointsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractId: $contractId, ')
          ..write('startYearMonth: $startYearMonth, ')
          ..write('endYearMonth: $endYearMonth, ')
          ..write('point: $point, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DvcPointUsages extends Table
    with TableInfo<DvcPointUsages, SqliteDvcPointUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DvcPointUsages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contractIdMeta = const VerificationMeta(
    'contractId',
  );
  late final GeneratedColumn<String> contractId = GeneratedColumn<String>(
    'contract_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES dvc_point_contracts(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _usageYearMonthMeta = const VerificationMeta(
    'usageYearMonth',
  );
  late final GeneratedColumn<int> usageYearMonth = GeneratedColumn<int>(
    'usage_year_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _usedPointMeta = const VerificationMeta(
    'usedPoint',
  );
  late final GeneratedColumn<int> usedPoint = GeneratedColumn<int>(
    'used_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    contractId,
    usageYearMonth,
    usedPoint,
    memo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dvc_point_usages';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteDvcPointUsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('contract_id')) {
      context.handle(
        _contractIdMeta,
        contractId.isAcceptableOrUnknown(data['contract_id']!, _contractIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contractIdMeta);
    }
    if (data.containsKey('usage_year_month')) {
      context.handle(
        _usageYearMonthMeta,
        usageYearMonth.isAcceptableOrUnknown(
          data['usage_year_month']!,
          _usageYearMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usageYearMonthMeta);
    }
    if (data.containsKey('used_point')) {
      context.handle(
        _usedPointMeta,
        usedPoint.isAcceptableOrUnknown(data['used_point']!, _usedPointMeta),
      );
    } else if (isInserting) {
      context.missing(_usedPointMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteDvcPointUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteDvcPointUsageRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      contractId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract_id'],
      )!,
      usageYearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usage_year_month'],
      )!,
      usedPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_point'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
    );
  }

  @override
  DvcPointUsages createAlias(String alias) {
    return DvcPointUsages(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteDvcPointUsageRow extends DataClass
    implements Insertable<SqliteDvcPointUsageRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String contractId;
  final int usageYearMonth;
  final int usedPoint;
  final String? memo;
  const SqliteDvcPointUsageRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.contractId,
    required this.usageYearMonth,
    required this.usedPoint,
    this.memo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['contract_id'] = Variable<String>(contractId);
    map['usage_year_month'] = Variable<int>(usageYearMonth);
    map['used_point'] = Variable<int>(usedPoint);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    return map;
  }

  DvcPointUsagesCompanion toCompanion(bool nullToAbsent) {
    return DvcPointUsagesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      contractId: Value(contractId),
      usageYearMonth: Value(usageYearMonth),
      usedPoint: Value(usedPoint),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
    );
  }

  factory SqliteDvcPointUsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteDvcPointUsageRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      contractId: serializer.fromJson<String>(json['contract_id']),
      usageYearMonth: serializer.fromJson<int>(json['usage_year_month']),
      usedPoint: serializer.fromJson<int>(json['used_point']),
      memo: serializer.fromJson<String?>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'contract_id': serializer.toJson<String>(contractId),
      'usage_year_month': serializer.toJson<int>(usageYearMonth),
      'used_point': serializer.toJson<int>(usedPoint),
      'memo': serializer.toJson<String?>(memo),
    };
  }

  SqliteDvcPointUsageRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? contractId,
    int? usageYearMonth,
    int? usedPoint,
    Value<String?> memo = const Value.absent(),
  }) => SqliteDvcPointUsageRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    contractId: contractId ?? this.contractId,
    usageYearMonth: usageYearMonth ?? this.usageYearMonth,
    usedPoint: usedPoint ?? this.usedPoint,
    memo: memo.present ? memo.value : this.memo,
  );
  SqliteDvcPointUsageRow copyWithCompanion(DvcPointUsagesCompanion data) {
    return SqliteDvcPointUsageRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      contractId: data.contractId.present
          ? data.contractId.value
          : this.contractId,
      usageYearMonth: data.usageYearMonth.present
          ? data.usageYearMonth.value
          : this.usageYearMonth,
      usedPoint: data.usedPoint.present ? data.usedPoint.value : this.usedPoint,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteDvcPointUsageRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractId: $contractId, ')
          ..write('usageYearMonth: $usageYearMonth, ')
          ..write('usedPoint: $usedPoint, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    contractId,
    usageYearMonth,
    usedPoint,
    memo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteDvcPointUsageRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.contractId == this.contractId &&
          other.usageYearMonth == this.usageYearMonth &&
          other.usedPoint == this.usedPoint &&
          other.memo == this.memo);
}

class DvcPointUsagesCompanion extends UpdateCompanion<SqliteDvcPointUsageRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> contractId;
  final Value<int> usageYearMonth;
  final Value<int> usedPoint;
  final Value<String?> memo;
  final Value<int> rowid;
  const DvcPointUsagesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.contractId = const Value.absent(),
    this.usageYearMonth = const Value.absent(),
    this.usedPoint = const Value.absent(),
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DvcPointUsagesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String contractId,
    required int usageYearMonth,
    required int usedPoint,
    this.memo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       contractId = Value(contractId),
       usageYearMonth = Value(usageYearMonth),
       usedPoint = Value(usedPoint);
  static Insertable<SqliteDvcPointUsageRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? contractId,
    Expression<int>? usageYearMonth,
    Expression<int>? usedPoint,
    Expression<String>? memo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (contractId != null) 'contract_id': contractId,
      if (usageYearMonth != null) 'usage_year_month': usageYearMonth,
      if (usedPoint != null) 'used_point': usedPoint,
      if (memo != null) 'memo': memo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DvcPointUsagesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? contractId,
    Value<int>? usageYearMonth,
    Value<int>? usedPoint,
    Value<String?>? memo,
    Value<int>? rowid,
  }) {
    return DvcPointUsagesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      contractId: contractId ?? this.contractId,
      usageYearMonth: usageYearMonth ?? this.usageYearMonth,
      usedPoint: usedPoint ?? this.usedPoint,
      memo: memo ?? this.memo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (contractId.present) {
      map['contract_id'] = Variable<String>(contractId.value);
    }
    if (usageYearMonth.present) {
      map['usage_year_month'] = Variable<int>(usageYearMonth.value);
    }
    if (usedPoint.present) {
      map['used_point'] = Variable<int>(usedPoint.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DvcPointUsagesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contractId: $contractId, ')
          ..write('usageYearMonth: $usageYearMonth, ')
          ..write('usedPoint: $usedPoint, ')
          ..write('memo: $memo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CalendarLabels extends Table
    with TableInfo<CalendarLabels, SqliteCalendarLabelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CalendarLabels(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(color) = 7 AND substr(color, 1, 1) = \'#\' AND substr(color, 2) NOT GLOB \'*[^0-9a-fA-F]*\')',
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  late final GeneratedColumn<String> textColor = GeneratedColumn<String>(
    'text_color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'#FFFFFF\' CHECK (length(text_color) = 7 AND substr(text_color, 1, 1) = \'#\' AND substr(text_color, 2) NOT GLOB \'*[^0-9a-fA-F]*\')',
    defaultValue: const CustomExpression('\'#FFFFFF\''),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (sort_order >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    name,
    color,
    textColor,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_labels';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteCalendarLabelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, groupId},
  ];
  @override
  SqliteCalendarLabelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteCalendarLabelRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_color'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  CalendarLabels createAlias(String alias) {
    return CalendarLabels(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(id, group_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteCalendarLabelRow extends DataClass
    implements Insertable<SqliteCalendarLabelRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String name;
  final String color;
  final String textColor;
  final int sortOrder;
  const SqliteCalendarLabelRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.name,
    required this.color,
    required this.textColor,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    map['text_color'] = Variable<String>(textColor);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CalendarLabelsCompanion toCompanion(bool nullToAbsent) {
    return CalendarLabelsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      color: Value(color),
      textColor: Value(textColor),
      sortOrder: Value(sortOrder),
    );
  }

  factory SqliteCalendarLabelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteCalendarLabelRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      textColor: serializer.fromJson<String>(json['text_color']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'text_color': serializer.toJson<String>(textColor),
      'sort_order': serializer.toJson<int>(sortOrder),
    };
  }

  SqliteCalendarLabelRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? name,
    String? color,
    String? textColor,
    int? sortOrder,
  }) => SqliteCalendarLabelRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    color: color ?? this.color,
    textColor: textColor ?? this.textColor,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SqliteCalendarLabelRow copyWithCompanion(CalendarLabelsCompanion data) {
    return SqliteCalendarLabelRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteCalendarLabelRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    name,
    color,
    textColor,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteCalendarLabelRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.color == this.color &&
          other.textColor == this.textColor &&
          other.sortOrder == this.sortOrder);
}

class CalendarLabelsCompanion extends UpdateCompanion<SqliteCalendarLabelRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<String> color;
  final Value<String> textColor;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CalendarLabelsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarLabelsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String name,
    required String color,
    this.textColor = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       color = Value(color);
  static Insertable<SqliteCalendarLabelRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? textColor,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (textColor != null) 'text_color': textColor,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarLabelsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? name,
    Value<String>? color,
    Value<String>? textColor,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return CalendarLabelsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<String>(textColor.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarLabelsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CalendarEvents extends Table
    with TableInfo<CalendarEvents, SqliteCalendarEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CalendarEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _notificationMinutesBeforeMeta =
      const VerificationMeta('notificationMinutesBefore');
  late final GeneratedColumn<String> notificationMinutesBefore =
      GeneratedColumn<String>(
        'notification_minutes_before',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'NOT NULL DEFAULT \'[]\'',
        defaultValue: const CustomExpression('\'[]\''),
      );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _labelIdMeta = const VerificationMeta(
    'labelId',
  );
  late final GeneratedColumn<String> labelId = GeneratedColumn<String>(
    'label_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _labelTypeMeta = const VerificationMeta(
    'labelType',
  );
  late final GeneratedColumn<String> labelType = GeneratedColumn<String>(
    'label_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(title)) > 0)',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _locationNameMeta = const VerificationMeta(
    'locationName',
  );
  late final GeneratedColumn<String> locationName = GeneratedColumn<String>(
    'location_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _startDateTimeMeta = const VerificationMeta(
    'startDateTime',
  );
  late final GeneratedColumn<int> startDateTime = GeneratedColumn<int>(
    'start_date_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _endDateTimeMeta = const VerificationMeta(
    'endDateTime',
  );
  late final GeneratedColumn<int> endDateTime = GeneratedColumn<int>(
    'end_date_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (end_date_time >= start_date_time)',
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  late final GeneratedColumn<int> isAllDay = GeneratedColumn<int>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_all_day IN (0, 1))',
  );
  static const VerificationMeta _recurrenceRuleMeta = const VerificationMeta(
    'recurrenceRule',
  );
  late final GeneratedColumn<String> recurrenceRule = GeneratedColumn<String>(
    'recurrence_rule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _recurrenceEndDateTimeMeta =
      const VerificationMeta('recurrenceEndDateTime');
  late final GeneratedColumn<int> recurrenceEndDateTime = GeneratedColumn<int>(
    'recurrence_end_date_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _overridesFingerprintMeta =
      const VerificationMeta('overridesFingerprint');
  late final GeneratedColumn<String> overridesFingerprint =
      GeneratedColumn<String>(
        'overrides_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'NOT NULL DEFAULT \'[]\'',
        defaultValue: const CustomExpression('\'[]\''),
      );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _singleTimeZoneMeta = const VerificationMeta(
    'singleTimeZone',
  );
  late final GeneratedColumn<String> singleTimeZone = GeneratedColumn<String>(
    'single_time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endTimeZoneMeta = const VerificationMeta(
    'endTimeZone',
  );
  late final GeneratedColumn<String> endTimeZone = GeneratedColumn<String>(
    'end_time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    notificationMinutesBefore,
    id,
    groupId,
    labelId,
    labelType,
    memberId,
    title,
    url,
    memo,
    locationName,
    latitude,
    longitude,
    startDateTime,
    endDateTime,
    isAllDay,
    recurrenceRule,
    recurrenceEndDateTime,
    overridesFingerprint,
    timeZone,
    singleTimeZone,
    endTimeZone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteCalendarEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('notification_minutes_before')) {
      context.handle(
        _notificationMinutesBeforeMeta,
        notificationMinutesBefore.isAcceptableOrUnknown(
          data['notification_minutes_before']!,
          _notificationMinutesBeforeMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('label_id')) {
      context.handle(
        _labelIdMeta,
        labelId.isAcceptableOrUnknown(data['label_id']!, _labelIdMeta),
      );
    }
    if (data.containsKey('label_type')) {
      context.handle(
        _labelTypeMeta,
        labelType.isAcceptableOrUnknown(data['label_type']!, _labelTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_labelTypeMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('location_name')) {
      context.handle(
        _locationNameMeta,
        locationName.isAcceptableOrUnknown(
          data['location_name']!,
          _locationNameMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('start_date_time')) {
      context.handle(
        _startDateTimeMeta,
        startDateTime.isAcceptableOrUnknown(
          data['start_date_time']!,
          _startDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startDateTimeMeta);
    }
    if (data.containsKey('end_date_time')) {
      context.handle(
        _endDateTimeMeta,
        endDateTime.isAcceptableOrUnknown(
          data['end_date_time']!,
          _endDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endDateTimeMeta);
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    } else if (isInserting) {
      context.missing(_isAllDayMeta);
    }
    if (data.containsKey('recurrence_rule')) {
      context.handle(
        _recurrenceRuleMeta,
        recurrenceRule.isAcceptableOrUnknown(
          data['recurrence_rule']!,
          _recurrenceRuleMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_end_date_time')) {
      context.handle(
        _recurrenceEndDateTimeMeta,
        recurrenceEndDateTime.isAcceptableOrUnknown(
          data['recurrence_end_date_time']!,
          _recurrenceEndDateTimeMeta,
        ),
      );
    }
    if (data.containsKey('overrides_fingerprint')) {
      context.handle(
        _overridesFingerprintMeta,
        overridesFingerprint.isAcceptableOrUnknown(
          data['overrides_fingerprint']!,
          _overridesFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    }
    if (data.containsKey('single_time_zone')) {
      context.handle(
        _singleTimeZoneMeta,
        singleTimeZone.isAcceptableOrUnknown(
          data['single_time_zone']!,
          _singleTimeZoneMeta,
        ),
      );
    }
    if (data.containsKey('end_time_zone')) {
      context.handle(
        _endTimeZoneMeta,
        endTimeZone.isAcceptableOrUnknown(
          data['end_time_zone']!,
          _endTimeZoneMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, groupId},
  ];
  @override
  SqliteCalendarEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteCalendarEventRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      notificationMinutesBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_minutes_before'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      labelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_id'],
      ),
      labelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_type'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      )!,
      locationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      startDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_date_time'],
      )!,
      endDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_date_time'],
      )!,
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_all_day'],
      )!,
      recurrenceRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_rule'],
      ),
      recurrenceEndDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_end_date_time'],
      ),
      overridesFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overrides_fingerprint'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      ),
      singleTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}single_time_zone'],
      ),
      endTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time_zone'],
      ),
    );
  }

  @override
  CalendarEvents createAlias(String alias) {
    return CalendarEvents(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, group_id)',
    'CHECK((label_type = \'group\' AND member_id IS NULL AND label_id IS NULL)OR(label_type = \'member\' AND member_id IS NOT NULL AND length(trim(member_id)) > 0 AND label_id IS NULL)OR(label_type = \'custom\' AND member_id IS NULL AND label_id IS NOT NULL))',
    'CHECK(recurrence_rule IS NOT NULL OR time_zone IS NULL)',
    'CHECK(recurrence_rule IS NULL OR is_all_day = 1 OR length(trim(time_zone)) > 0)',
    'FOREIGN KEY(label_id, group_id)REFERENCES calendar_labels(id, group_id)ON DELETE NO ACTION',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteCalendarEventRow extends DataClass
    implements Insertable<SqliteCalendarEventRow> {
  final int createdAt;
  final int updatedAt;
  final String notificationMinutesBefore;
  final String id;
  final String groupId;
  final String? labelId;
  final String labelType;
  final String? memberId;
  final String title;
  final String url;
  final String memo;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final int startDateTime;
  final int endDateTime;
  final int isAllDay;
  final String? recurrenceRule;
  final int? recurrenceEndDateTime;
  final String overridesFingerprint;
  final String? timeZone;
  final String? singleTimeZone;
  final String? endTimeZone;
  const SqliteCalendarEventRow({
    required this.createdAt,
    required this.updatedAt,
    required this.notificationMinutesBefore,
    required this.id,
    required this.groupId,
    this.labelId,
    required this.labelType,
    this.memberId,
    required this.title,
    required this.url,
    required this.memo,
    required this.locationName,
    this.latitude,
    this.longitude,
    required this.startDateTime,
    required this.endDateTime,
    required this.isAllDay,
    this.recurrenceRule,
    this.recurrenceEndDateTime,
    required this.overridesFingerprint,
    this.timeZone,
    this.singleTimeZone,
    this.endTimeZone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['notification_minutes_before'] = Variable<String>(
      notificationMinutesBefore,
    );
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    if (!nullToAbsent || labelId != null) {
      map['label_id'] = Variable<String>(labelId);
    }
    map['label_type'] = Variable<String>(labelType);
    if (!nullToAbsent || memberId != null) {
      map['member_id'] = Variable<String>(memberId);
    }
    map['title'] = Variable<String>(title);
    map['url'] = Variable<String>(url);
    map['memo'] = Variable<String>(memo);
    map['location_name'] = Variable<String>(locationName);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    map['start_date_time'] = Variable<int>(startDateTime);
    map['end_date_time'] = Variable<int>(endDateTime);
    map['is_all_day'] = Variable<int>(isAllDay);
    if (!nullToAbsent || recurrenceRule != null) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule);
    }
    if (!nullToAbsent || recurrenceEndDateTime != null) {
      map['recurrence_end_date_time'] = Variable<int>(recurrenceEndDateTime);
    }
    map['overrides_fingerprint'] = Variable<String>(overridesFingerprint);
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
    }
    if (!nullToAbsent || singleTimeZone != null) {
      map['single_time_zone'] = Variable<String>(singleTimeZone);
    }
    if (!nullToAbsent || endTimeZone != null) {
      map['end_time_zone'] = Variable<String>(endTimeZone);
    }
    return map;
  }

  CalendarEventsCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      notificationMinutesBefore: Value(notificationMinutesBefore),
      id: Value(id),
      groupId: Value(groupId),
      labelId: labelId == null && nullToAbsent
          ? const Value.absent()
          : Value(labelId),
      labelType: Value(labelType),
      memberId: memberId == null && nullToAbsent
          ? const Value.absent()
          : Value(memberId),
      title: Value(title),
      url: Value(url),
      memo: Value(memo),
      locationName: Value(locationName),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      startDateTime: Value(startDateTime),
      endDateTime: Value(endDateTime),
      isAllDay: Value(isAllDay),
      recurrenceRule: recurrenceRule == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceRule),
      recurrenceEndDateTime: recurrenceEndDateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceEndDateTime),
      overridesFingerprint: Value(overridesFingerprint),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
      singleTimeZone: singleTimeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(singleTimeZone),
      endTimeZone: endTimeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(endTimeZone),
    );
  }

  factory SqliteCalendarEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteCalendarEventRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      notificationMinutesBefore: serializer.fromJson<String>(
        json['notification_minutes_before'],
      ),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      labelId: serializer.fromJson<String?>(json['label_id']),
      labelType: serializer.fromJson<String>(json['label_type']),
      memberId: serializer.fromJson<String?>(json['member_id']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String>(json['url']),
      memo: serializer.fromJson<String>(json['memo']),
      locationName: serializer.fromJson<String>(json['location_name']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      startDateTime: serializer.fromJson<int>(json['start_date_time']),
      endDateTime: serializer.fromJson<int>(json['end_date_time']),
      isAllDay: serializer.fromJson<int>(json['is_all_day']),
      recurrenceRule: serializer.fromJson<String?>(json['recurrence_rule']),
      recurrenceEndDateTime: serializer.fromJson<int?>(
        json['recurrence_end_date_time'],
      ),
      overridesFingerprint: serializer.fromJson<String>(
        json['overrides_fingerprint'],
      ),
      timeZone: serializer.fromJson<String?>(json['time_zone']),
      singleTimeZone: serializer.fromJson<String?>(json['single_time_zone']),
      endTimeZone: serializer.fromJson<String?>(json['end_time_zone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'notification_minutes_before': serializer.toJson<String>(
        notificationMinutesBefore,
      ),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'label_id': serializer.toJson<String?>(labelId),
      'label_type': serializer.toJson<String>(labelType),
      'member_id': serializer.toJson<String?>(memberId),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String>(url),
      'memo': serializer.toJson<String>(memo),
      'location_name': serializer.toJson<String>(locationName),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'start_date_time': serializer.toJson<int>(startDateTime),
      'end_date_time': serializer.toJson<int>(endDateTime),
      'is_all_day': serializer.toJson<int>(isAllDay),
      'recurrence_rule': serializer.toJson<String?>(recurrenceRule),
      'recurrence_end_date_time': serializer.toJson<int?>(
        recurrenceEndDateTime,
      ),
      'overrides_fingerprint': serializer.toJson<String>(overridesFingerprint),
      'time_zone': serializer.toJson<String?>(timeZone),
      'single_time_zone': serializer.toJson<String?>(singleTimeZone),
      'end_time_zone': serializer.toJson<String?>(endTimeZone),
    };
  }

  SqliteCalendarEventRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? notificationMinutesBefore,
    String? id,
    String? groupId,
    Value<String?> labelId = const Value.absent(),
    String? labelType,
    Value<String?> memberId = const Value.absent(),
    String? title,
    String? url,
    String? memo,
    String? locationName,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    int? startDateTime,
    int? endDateTime,
    int? isAllDay,
    Value<String?> recurrenceRule = const Value.absent(),
    Value<int?> recurrenceEndDateTime = const Value.absent(),
    String? overridesFingerprint,
    Value<String?> timeZone = const Value.absent(),
    Value<String?> singleTimeZone = const Value.absent(),
    Value<String?> endTimeZone = const Value.absent(),
  }) => SqliteCalendarEventRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    notificationMinutesBefore:
        notificationMinutesBefore ?? this.notificationMinutesBefore,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    labelId: labelId.present ? labelId.value : this.labelId,
    labelType: labelType ?? this.labelType,
    memberId: memberId.present ? memberId.value : this.memberId,
    title: title ?? this.title,
    url: url ?? this.url,
    memo: memo ?? this.memo,
    locationName: locationName ?? this.locationName,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    startDateTime: startDateTime ?? this.startDateTime,
    endDateTime: endDateTime ?? this.endDateTime,
    isAllDay: isAllDay ?? this.isAllDay,
    recurrenceRule: recurrenceRule.present
        ? recurrenceRule.value
        : this.recurrenceRule,
    recurrenceEndDateTime: recurrenceEndDateTime.present
        ? recurrenceEndDateTime.value
        : this.recurrenceEndDateTime,
    overridesFingerprint: overridesFingerprint ?? this.overridesFingerprint,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
    singleTimeZone: singleTimeZone.present
        ? singleTimeZone.value
        : this.singleTimeZone,
    endTimeZone: endTimeZone.present ? endTimeZone.value : this.endTimeZone,
  );
  SqliteCalendarEventRow copyWithCompanion(CalendarEventsCompanion data) {
    return SqliteCalendarEventRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      notificationMinutesBefore: data.notificationMinutesBefore.present
          ? data.notificationMinutesBefore.value
          : this.notificationMinutesBefore,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      labelId: data.labelId.present ? data.labelId.value : this.labelId,
      labelType: data.labelType.present ? data.labelType.value : this.labelType,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      memo: data.memo.present ? data.memo.value : this.memo,
      locationName: data.locationName.present
          ? data.locationName.value
          : this.locationName,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      startDateTime: data.startDateTime.present
          ? data.startDateTime.value
          : this.startDateTime,
      endDateTime: data.endDateTime.present
          ? data.endDateTime.value
          : this.endDateTime,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      recurrenceRule: data.recurrenceRule.present
          ? data.recurrenceRule.value
          : this.recurrenceRule,
      recurrenceEndDateTime: data.recurrenceEndDateTime.present
          ? data.recurrenceEndDateTime.value
          : this.recurrenceEndDateTime,
      overridesFingerprint: data.overridesFingerprint.present
          ? data.overridesFingerprint.value
          : this.overridesFingerprint,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      singleTimeZone: data.singleTimeZone.present
          ? data.singleTimeZone.value
          : this.singleTimeZone,
      endTimeZone: data.endTimeZone.present
          ? data.endTimeZone.value
          : this.endTimeZone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteCalendarEventRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('notificationMinutesBefore: $notificationMinutesBefore, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('labelId: $labelId, ')
          ..write('labelType: $labelType, ')
          ..write('memberId: $memberId, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('memo: $memo, ')
          ..write('locationName: $locationName, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('startDateTime: $startDateTime, ')
          ..write('endDateTime: $endDateTime, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('recurrenceEndDateTime: $recurrenceEndDateTime, ')
          ..write('overridesFingerprint: $overridesFingerprint, ')
          ..write('timeZone: $timeZone, ')
          ..write('singleTimeZone: $singleTimeZone, ')
          ..write('endTimeZone: $endTimeZone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    updatedAt,
    notificationMinutesBefore,
    id,
    groupId,
    labelId,
    labelType,
    memberId,
    title,
    url,
    memo,
    locationName,
    latitude,
    longitude,
    startDateTime,
    endDateTime,
    isAllDay,
    recurrenceRule,
    recurrenceEndDateTime,
    overridesFingerprint,
    timeZone,
    singleTimeZone,
    endTimeZone,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteCalendarEventRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.notificationMinutesBefore == this.notificationMinutesBefore &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.labelId == this.labelId &&
          other.labelType == this.labelType &&
          other.memberId == this.memberId &&
          other.title == this.title &&
          other.url == this.url &&
          other.memo == this.memo &&
          other.locationName == this.locationName &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.startDateTime == this.startDateTime &&
          other.endDateTime == this.endDateTime &&
          other.isAllDay == this.isAllDay &&
          other.recurrenceRule == this.recurrenceRule &&
          other.recurrenceEndDateTime == this.recurrenceEndDateTime &&
          other.overridesFingerprint == this.overridesFingerprint &&
          other.timeZone == this.timeZone &&
          other.singleTimeZone == this.singleTimeZone &&
          other.endTimeZone == this.endTimeZone);
}

class CalendarEventsCompanion extends UpdateCompanion<SqliteCalendarEventRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> notificationMinutesBefore;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String?> labelId;
  final Value<String> labelType;
  final Value<String?> memberId;
  final Value<String> title;
  final Value<String> url;
  final Value<String> memo;
  final Value<String> locationName;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int> startDateTime;
  final Value<int> endDateTime;
  final Value<int> isAllDay;
  final Value<String?> recurrenceRule;
  final Value<int?> recurrenceEndDateTime;
  final Value<String> overridesFingerprint;
  final Value<String?> timeZone;
  final Value<String?> singleTimeZone;
  final Value<String?> endTimeZone;
  final Value<int> rowid;
  const CalendarEventsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.notificationMinutesBefore = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.labelId = const Value.absent(),
    this.labelType = const Value.absent(),
    this.memberId = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.memo = const Value.absent(),
    this.locationName = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.startDateTime = const Value.absent(),
    this.endDateTime = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.recurrenceRule = const Value.absent(),
    this.recurrenceEndDateTime = const Value.absent(),
    this.overridesFingerprint = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.singleTimeZone = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.notificationMinutesBefore = const Value.absent(),
    required String id,
    required String groupId,
    this.labelId = const Value.absent(),
    required String labelType,
    this.memberId = const Value.absent(),
    required String title,
    this.url = const Value.absent(),
    this.memo = const Value.absent(),
    this.locationName = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    required int startDateTime,
    required int endDateTime,
    required int isAllDay,
    this.recurrenceRule = const Value.absent(),
    this.recurrenceEndDateTime = const Value.absent(),
    this.overridesFingerprint = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.singleTimeZone = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       labelType = Value(labelType),
       title = Value(title),
       startDateTime = Value(startDateTime),
       endDateTime = Value(endDateTime),
       isAllDay = Value(isAllDay);
  static Insertable<SqliteCalendarEventRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? notificationMinutesBefore,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? labelId,
    Expression<String>? labelType,
    Expression<String>? memberId,
    Expression<String>? title,
    Expression<String>? url,
    Expression<String>? memo,
    Expression<String>? locationName,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? startDateTime,
    Expression<int>? endDateTime,
    Expression<int>? isAllDay,
    Expression<String>? recurrenceRule,
    Expression<int>? recurrenceEndDateTime,
    Expression<String>? overridesFingerprint,
    Expression<String>? timeZone,
    Expression<String>? singleTimeZone,
    Expression<String>? endTimeZone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (notificationMinutesBefore != null)
        'notification_minutes_before': notificationMinutesBefore,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (labelId != null) 'label_id': labelId,
      if (labelType != null) 'label_type': labelType,
      if (memberId != null) 'member_id': memberId,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (memo != null) 'memo': memo,
      if (locationName != null) 'location_name': locationName,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (startDateTime != null) 'start_date_time': startDateTime,
      if (endDateTime != null) 'end_date_time': endDateTime,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (recurrenceRule != null) 'recurrence_rule': recurrenceRule,
      if (recurrenceEndDateTime != null)
        'recurrence_end_date_time': recurrenceEndDateTime,
      if (overridesFingerprint != null)
        'overrides_fingerprint': overridesFingerprint,
      if (timeZone != null) 'time_zone': timeZone,
      if (singleTimeZone != null) 'single_time_zone': singleTimeZone,
      if (endTimeZone != null) 'end_time_zone': endTimeZone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? notificationMinutesBefore,
    Value<String>? id,
    Value<String>? groupId,
    Value<String?>? labelId,
    Value<String>? labelType,
    Value<String?>? memberId,
    Value<String>? title,
    Value<String>? url,
    Value<String>? memo,
    Value<String>? locationName,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int>? startDateTime,
    Value<int>? endDateTime,
    Value<int>? isAllDay,
    Value<String?>? recurrenceRule,
    Value<int?>? recurrenceEndDateTime,
    Value<String>? overridesFingerprint,
    Value<String?>? timeZone,
    Value<String?>? singleTimeZone,
    Value<String?>? endTimeZone,
    Value<int>? rowid,
  }) {
    return CalendarEventsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notificationMinutesBefore:
          notificationMinutesBefore ?? this.notificationMinutesBefore,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      labelId: labelId ?? this.labelId,
      labelType: labelType ?? this.labelType,
      memberId: memberId ?? this.memberId,
      title: title ?? this.title,
      url: url ?? this.url,
      memo: memo ?? this.memo,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      isAllDay: isAllDay ?? this.isAllDay,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      recurrenceEndDateTime:
          recurrenceEndDateTime ?? this.recurrenceEndDateTime,
      overridesFingerprint: overridesFingerprint ?? this.overridesFingerprint,
      timeZone: timeZone ?? this.timeZone,
      singleTimeZone: singleTimeZone ?? this.singleTimeZone,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (notificationMinutesBefore.present) {
      map['notification_minutes_before'] = Variable<String>(
        notificationMinutesBefore.value,
      );
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (labelId.present) {
      map['label_id'] = Variable<String>(labelId.value);
    }
    if (labelType.present) {
      map['label_type'] = Variable<String>(labelType.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (locationName.present) {
      map['location_name'] = Variable<String>(locationName.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (startDateTime.present) {
      map['start_date_time'] = Variable<int>(startDateTime.value);
    }
    if (endDateTime.present) {
      map['end_date_time'] = Variable<int>(endDateTime.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<int>(isAllDay.value);
    }
    if (recurrenceRule.present) {
      map['recurrence_rule'] = Variable<String>(recurrenceRule.value);
    }
    if (recurrenceEndDateTime.present) {
      map['recurrence_end_date_time'] = Variable<int>(
        recurrenceEndDateTime.value,
      );
    }
    if (overridesFingerprint.present) {
      map['overrides_fingerprint'] = Variable<String>(
        overridesFingerprint.value,
      );
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (singleTimeZone.present) {
      map['single_time_zone'] = Variable<String>(singleTimeZone.value);
    }
    if (endTimeZone.present) {
      map['end_time_zone'] = Variable<String>(endTimeZone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('notificationMinutesBefore: $notificationMinutesBefore, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('labelId: $labelId, ')
          ..write('labelType: $labelType, ')
          ..write('memberId: $memberId, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('memo: $memo, ')
          ..write('locationName: $locationName, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('startDateTime: $startDateTime, ')
          ..write('endDateTime: $endDateTime, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('recurrenceRule: $recurrenceRule, ')
          ..write('recurrenceEndDateTime: $recurrenceEndDateTime, ')
          ..write('overridesFingerprint: $overridesFingerprint, ')
          ..write('timeZone: $timeZone, ')
          ..write('singleTimeZone: $singleTimeZone, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CalendarEventOverrides extends Table
    with TableInfo<CalendarEventOverrides, SqliteCalendarEventOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CalendarEventOverrides(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _originalStartDateTimeMeta =
      const VerificationMeta('originalStartDateTime');
  late final GeneratedColumn<int> originalStartDateTime = GeneratedColumn<int>(
    'original_start_date_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _originalEndDateTimeMeta =
      const VerificationMeta('originalEndDateTime');
  late final GeneratedColumn<int> originalEndDateTime = GeneratedColumn<int>(
    'original_end_date_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (original_end_date_time >= original_start_date_time)',
  );
  static const VerificationMeta _isCancelledMeta = const VerificationMeta(
    'isCancelled',
  );
  late final GeneratedColumn<int> isCancelled = GeneratedColumn<int>(
    'is_cancelled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_cancelled = 1)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    eventId,
    groupId,
    originalStartDateTime,
    originalEndDateTime,
    isCancelled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_event_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteCalendarEventOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('original_start_date_time')) {
      context.handle(
        _originalStartDateTimeMeta,
        originalStartDateTime.isAcceptableOrUnknown(
          data['original_start_date_time']!,
          _originalStartDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalStartDateTimeMeta);
    }
    if (data.containsKey('original_end_date_time')) {
      context.handle(
        _originalEndDateTimeMeta,
        originalEndDateTime.isAcceptableOrUnknown(
          data['original_end_date_time']!,
          _originalEndDateTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalEndDateTimeMeta);
    }
    if (data.containsKey('is_cancelled')) {
      context.handle(
        _isCancelledMeta,
        isCancelled.isAcceptableOrUnknown(
          data['is_cancelled']!,
          _isCancelledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isCancelledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, originalStartDateTime};
  @override
  SqliteCalendarEventOverrideRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteCalendarEventOverrideRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      originalStartDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_start_date_time'],
      )!,
      originalEndDateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_end_date_time'],
      )!,
      isCancelled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_cancelled'],
      )!,
    );
  }

  @override
  CalendarEventOverrides createAlias(String alias) {
    return CalendarEventOverrides(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(event_id, original_start_date_time)',
    'FOREIGN KEY(event_id, group_id)REFERENCES calendar_events(id, group_id)ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteCalendarEventOverrideRow extends DataClass
    implements Insertable<SqliteCalendarEventOverrideRow> {
  final int createdAt;
  final int updatedAt;
  final String eventId;
  final String groupId;
  final int originalStartDateTime;
  final int originalEndDateTime;
  final int isCancelled;
  const SqliteCalendarEventOverrideRow({
    required this.createdAt,
    required this.updatedAt,
    required this.eventId,
    required this.groupId,
    required this.originalStartDateTime,
    required this.originalEndDateTime,
    required this.isCancelled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['event_id'] = Variable<String>(eventId);
    map['group_id'] = Variable<String>(groupId);
    map['original_start_date_time'] = Variable<int>(originalStartDateTime);
    map['original_end_date_time'] = Variable<int>(originalEndDateTime);
    map['is_cancelled'] = Variable<int>(isCancelled);
    return map;
  }

  CalendarEventOverridesCompanion toCompanion(bool nullToAbsent) {
    return CalendarEventOverridesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      eventId: Value(eventId),
      groupId: Value(groupId),
      originalStartDateTime: Value(originalStartDateTime),
      originalEndDateTime: Value(originalEndDateTime),
      isCancelled: Value(isCancelled),
    );
  }

  factory SqliteCalendarEventOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteCalendarEventOverrideRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      eventId: serializer.fromJson<String>(json['event_id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      originalStartDateTime: serializer.fromJson<int>(
        json['original_start_date_time'],
      ),
      originalEndDateTime: serializer.fromJson<int>(
        json['original_end_date_time'],
      ),
      isCancelled: serializer.fromJson<int>(json['is_cancelled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'event_id': serializer.toJson<String>(eventId),
      'group_id': serializer.toJson<String>(groupId),
      'original_start_date_time': serializer.toJson<int>(originalStartDateTime),
      'original_end_date_time': serializer.toJson<int>(originalEndDateTime),
      'is_cancelled': serializer.toJson<int>(isCancelled),
    };
  }

  SqliteCalendarEventOverrideRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? eventId,
    String? groupId,
    int? originalStartDateTime,
    int? originalEndDateTime,
    int? isCancelled,
  }) => SqliteCalendarEventOverrideRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    eventId: eventId ?? this.eventId,
    groupId: groupId ?? this.groupId,
    originalStartDateTime: originalStartDateTime ?? this.originalStartDateTime,
    originalEndDateTime: originalEndDateTime ?? this.originalEndDateTime,
    isCancelled: isCancelled ?? this.isCancelled,
  );
  SqliteCalendarEventOverrideRow copyWithCompanion(
    CalendarEventOverridesCompanion data,
  ) {
    return SqliteCalendarEventOverrideRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      originalStartDateTime: data.originalStartDateTime.present
          ? data.originalStartDateTime.value
          : this.originalStartDateTime,
      originalEndDateTime: data.originalEndDateTime.present
          ? data.originalEndDateTime.value
          : this.originalEndDateTime,
      isCancelled: data.isCancelled.present
          ? data.isCancelled.value
          : this.isCancelled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteCalendarEventOverrideRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('eventId: $eventId, ')
          ..write('groupId: $groupId, ')
          ..write('originalStartDateTime: $originalStartDateTime, ')
          ..write('originalEndDateTime: $originalEndDateTime, ')
          ..write('isCancelled: $isCancelled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    eventId,
    groupId,
    originalStartDateTime,
    originalEndDateTime,
    isCancelled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteCalendarEventOverrideRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.eventId == this.eventId &&
          other.groupId == this.groupId &&
          other.originalStartDateTime == this.originalStartDateTime &&
          other.originalEndDateTime == this.originalEndDateTime &&
          other.isCancelled == this.isCancelled);
}

class CalendarEventOverridesCompanion
    extends UpdateCompanion<SqliteCalendarEventOverrideRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> eventId;
  final Value<String> groupId;
  final Value<int> originalStartDateTime;
  final Value<int> originalEndDateTime;
  final Value<int> isCancelled;
  final Value<int> rowid;
  const CalendarEventOverridesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.eventId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.originalStartDateTime = const Value.absent(),
    this.originalEndDateTime = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarEventOverridesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String eventId,
    required String groupId,
    required int originalStartDateTime,
    required int originalEndDateTime,
    required int isCancelled,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       groupId = Value(groupId),
       originalStartDateTime = Value(originalStartDateTime),
       originalEndDateTime = Value(originalEndDateTime),
       isCancelled = Value(isCancelled);
  static Insertable<SqliteCalendarEventOverrideRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? eventId,
    Expression<String>? groupId,
    Expression<int>? originalStartDateTime,
    Expression<int>? originalEndDateTime,
    Expression<int>? isCancelled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (eventId != null) 'event_id': eventId,
      if (groupId != null) 'group_id': groupId,
      if (originalStartDateTime != null)
        'original_start_date_time': originalStartDateTime,
      if (originalEndDateTime != null)
        'original_end_date_time': originalEndDateTime,
      if (isCancelled != null) 'is_cancelled': isCancelled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarEventOverridesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? eventId,
    Value<String>? groupId,
    Value<int>? originalStartDateTime,
    Value<int>? originalEndDateTime,
    Value<int>? isCancelled,
    Value<int>? rowid,
  }) {
    return CalendarEventOverridesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      eventId: eventId ?? this.eventId,
      groupId: groupId ?? this.groupId,
      originalStartDateTime:
          originalStartDateTime ?? this.originalStartDateTime,
      originalEndDateTime: originalEndDateTime ?? this.originalEndDateTime,
      isCancelled: isCancelled ?? this.isCancelled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (originalStartDateTime.present) {
      map['original_start_date_time'] = Variable<int>(
        originalStartDateTime.value,
      );
    }
    if (originalEndDateTime.present) {
      map['original_end_date_time'] = Variable<int>(originalEndDateTime.value);
    }
    if (isCancelled.present) {
      map['is_cancelled'] = Variable<int>(isCancelled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarEventOverridesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('eventId: $eventId, ')
          ..write('groupId: $groupId, ')
          ..write('originalStartDateTime: $originalStartDateTime, ')
          ..write('originalEndDateTime: $originalEndDateTime, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DeletedMembers extends Table
    with TableInfo<DeletedMembers, SqliteDeletedMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DeletedMembers(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _hiraganaFirstNameMeta = const VerificationMeta(
    'hiraganaFirstName',
  );
  late final GeneratedColumn<String> hiraganaFirstName =
      GeneratedColumn<String>(
        'hiragana_first_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _hiraganaLastNameMeta = const VerificationMeta(
    'hiraganaLastName',
  );
  late final GeneratedColumn<String> hiraganaLastName = GeneratedColumn<String>(
    'hiragana_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kanjiFirstNameMeta = const VerificationMeta(
    'kanjiFirstName',
  );
  late final GeneratedColumn<String> kanjiFirstName = GeneratedColumn<String>(
    'kanji_first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _kanjiLastNameMeta = const VerificationMeta(
    'kanjiLastName',
  );
  late final GeneratedColumn<String> kanjiLastName = GeneratedColumn<String>(
    'kanji_last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _birthdayMeta = const VerificationMeta(
    'birthday',
  );
  late final GeneratedColumn<int> birthday = GeneratedColumn<int>(
    'birthday',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    accountId,
    ownerId,
    hiraganaFirstName,
    hiraganaLastName,
    kanjiFirstName,
    kanjiLastName,
    firstName,
    lastName,
    displayName,
    type,
    birthday,
    gender,
    email,
    phoneNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteDeletedMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('hiragana_first_name')) {
      context.handle(
        _hiraganaFirstNameMeta,
        hiraganaFirstName.isAcceptableOrUnknown(
          data['hiragana_first_name']!,
          _hiraganaFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('hiragana_last_name')) {
      context.handle(
        _hiraganaLastNameMeta,
        hiraganaLastName.isAcceptableOrUnknown(
          data['hiragana_last_name']!,
          _hiraganaLastNameMeta,
        ),
      );
    }
    if (data.containsKey('kanji_first_name')) {
      context.handle(
        _kanjiFirstNameMeta,
        kanjiFirstName.isAcceptableOrUnknown(
          data['kanji_first_name']!,
          _kanjiFirstNameMeta,
        ),
      );
    }
    if (data.containsKey('kanji_last_name')) {
      context.handle(
        _kanjiLastNameMeta,
        kanjiLastName.isAcceptableOrUnknown(
          data['kanji_last_name']!,
          _kanjiLastNameMeta,
        ),
      );
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('birthday')) {
      context.handle(
        _birthdayMeta,
        birthday.isAcceptableOrUnknown(data['birthday']!, _birthdayMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteDeletedMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteDeletedMemberRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      hiraganaFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hiragana_first_name'],
      ),
      hiraganaLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hiragana_last_name'],
      ),
      kanjiFirstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_first_name'],
      ),
      kanjiLastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_last_name'],
      ),
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      birthday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birthday'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
    );
  }

  @override
  DeletedMembers createAlias(String alias) {
    return DeletedMembers(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteDeletedMemberRow extends DataClass
    implements Insertable<SqliteDeletedMemberRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String? accountId;
  final String? ownerId;
  final String? hiraganaFirstName;
  final String? hiraganaLastName;
  final String? kanjiFirstName;
  final String? kanjiLastName;
  final String? firstName;
  final String? lastName;
  final String displayName;
  final String? type;
  final int? birthday;
  final String? gender;
  final String? email;
  final String? phoneNumber;
  const SqliteDeletedMemberRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    this.accountId,
    this.ownerId,
    this.hiraganaFirstName,
    this.hiraganaLastName,
    this.kanjiFirstName,
    this.kanjiLastName,
    this.firstName,
    this.lastName,
    required this.displayName,
    this.type,
    this.birthday,
    this.gender,
    this.email,
    this.phoneNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || hiraganaFirstName != null) {
      map['hiragana_first_name'] = Variable<String>(hiraganaFirstName);
    }
    if (!nullToAbsent || hiraganaLastName != null) {
      map['hiragana_last_name'] = Variable<String>(hiraganaLastName);
    }
    if (!nullToAbsent || kanjiFirstName != null) {
      map['kanji_first_name'] = Variable<String>(kanjiFirstName);
    }
    if (!nullToAbsent || kanjiLastName != null) {
      map['kanji_last_name'] = Variable<String>(kanjiLastName);
    }
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || birthday != null) {
      map['birthday'] = Variable<int>(birthday);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    return map;
  }

  DeletedMembersCompanion toCompanion(bool nullToAbsent) {
    return DeletedMembersCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      hiraganaFirstName: hiraganaFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(hiraganaFirstName),
      hiraganaLastName: hiraganaLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(hiraganaLastName),
      kanjiFirstName: kanjiFirstName == null && nullToAbsent
          ? const Value.absent()
          : Value(kanjiFirstName),
      kanjiLastName: kanjiLastName == null && nullToAbsent
          ? const Value.absent()
          : Value(kanjiLastName),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      displayName: Value(displayName),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      birthday: birthday == null && nullToAbsent
          ? const Value.absent()
          : Value(birthday),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
    );
  }

  factory SqliteDeletedMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteDeletedMemberRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String?>(json['account_id']),
      ownerId: serializer.fromJson<String?>(json['owner_id']),
      hiraganaFirstName: serializer.fromJson<String?>(
        json['hiragana_first_name'],
      ),
      hiraganaLastName: serializer.fromJson<String?>(
        json['hiragana_last_name'],
      ),
      kanjiFirstName: serializer.fromJson<String?>(json['kanji_first_name']),
      kanjiLastName: serializer.fromJson<String?>(json['kanji_last_name']),
      firstName: serializer.fromJson<String?>(json['first_name']),
      lastName: serializer.fromJson<String?>(json['last_name']),
      displayName: serializer.fromJson<String>(json['display_name']),
      type: serializer.fromJson<String?>(json['type']),
      birthday: serializer.fromJson<int?>(json['birthday']),
      gender: serializer.fromJson<String?>(json['gender']),
      email: serializer.fromJson<String?>(json['email']),
      phoneNumber: serializer.fromJson<String?>(json['phone_number']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'account_id': serializer.toJson<String?>(accountId),
      'owner_id': serializer.toJson<String?>(ownerId),
      'hiragana_first_name': serializer.toJson<String?>(hiraganaFirstName),
      'hiragana_last_name': serializer.toJson<String?>(hiraganaLastName),
      'kanji_first_name': serializer.toJson<String?>(kanjiFirstName),
      'kanji_last_name': serializer.toJson<String?>(kanjiLastName),
      'first_name': serializer.toJson<String?>(firstName),
      'last_name': serializer.toJson<String?>(lastName),
      'display_name': serializer.toJson<String>(displayName),
      'type': serializer.toJson<String?>(type),
      'birthday': serializer.toJson<int?>(birthday),
      'gender': serializer.toJson<String?>(gender),
      'email': serializer.toJson<String?>(email),
      'phone_number': serializer.toJson<String?>(phoneNumber),
    };
  }

  SqliteDeletedMemberRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    Value<String?> accountId = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    Value<String?> hiraganaFirstName = const Value.absent(),
    Value<String?> hiraganaLastName = const Value.absent(),
    Value<String?> kanjiFirstName = const Value.absent(),
    Value<String?> kanjiLastName = const Value.absent(),
    Value<String?> firstName = const Value.absent(),
    Value<String?> lastName = const Value.absent(),
    String? displayName,
    Value<String?> type = const Value.absent(),
    Value<int?> birthday = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> phoneNumber = const Value.absent(),
  }) => SqliteDeletedMemberRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    accountId: accountId.present ? accountId.value : this.accountId,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    hiraganaFirstName: hiraganaFirstName.present
        ? hiraganaFirstName.value
        : this.hiraganaFirstName,
    hiraganaLastName: hiraganaLastName.present
        ? hiraganaLastName.value
        : this.hiraganaLastName,
    kanjiFirstName: kanjiFirstName.present
        ? kanjiFirstName.value
        : this.kanjiFirstName,
    kanjiLastName: kanjiLastName.present
        ? kanjiLastName.value
        : this.kanjiLastName,
    firstName: firstName.present ? firstName.value : this.firstName,
    lastName: lastName.present ? lastName.value : this.lastName,
    displayName: displayName ?? this.displayName,
    type: type.present ? type.value : this.type,
    birthday: birthday.present ? birthday.value : this.birthday,
    gender: gender.present ? gender.value : this.gender,
    email: email.present ? email.value : this.email,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
  );
  SqliteDeletedMemberRow copyWithCompanion(DeletedMembersCompanion data) {
    return SqliteDeletedMemberRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      hiraganaFirstName: data.hiraganaFirstName.present
          ? data.hiraganaFirstName.value
          : this.hiraganaFirstName,
      hiraganaLastName: data.hiraganaLastName.present
          ? data.hiraganaLastName.value
          : this.hiraganaLastName,
      kanjiFirstName: data.kanjiFirstName.present
          ? data.kanjiFirstName.value
          : this.kanjiFirstName,
      kanjiLastName: data.kanjiLastName.present
          ? data.kanjiLastName.value
          : this.kanjiLastName,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      type: data.type.present ? data.type.value : this.type,
      birthday: data.birthday.present ? data.birthday.value : this.birthday,
      gender: data.gender.present ? data.gender.value : this.gender,
      email: data.email.present ? data.email.value : this.email,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteDeletedMemberRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('ownerId: $ownerId, ')
          ..write('hiraganaFirstName: $hiraganaFirstName, ')
          ..write('hiraganaLastName: $hiraganaLastName, ')
          ..write('kanjiFirstName: $kanjiFirstName, ')
          ..write('kanjiLastName: $kanjiLastName, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('type: $type, ')
          ..write('birthday: $birthday, ')
          ..write('gender: $gender, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    accountId,
    ownerId,
    hiraganaFirstName,
    hiraganaLastName,
    kanjiFirstName,
    kanjiLastName,
    firstName,
    lastName,
    displayName,
    type,
    birthday,
    gender,
    email,
    phoneNumber,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteDeletedMemberRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.ownerId == this.ownerId &&
          other.hiraganaFirstName == this.hiraganaFirstName &&
          other.hiraganaLastName == this.hiraganaLastName &&
          other.kanjiFirstName == this.kanjiFirstName &&
          other.kanjiLastName == this.kanjiLastName &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.displayName == this.displayName &&
          other.type == this.type &&
          other.birthday == this.birthday &&
          other.gender == this.gender &&
          other.email == this.email &&
          other.phoneNumber == this.phoneNumber);
}

class DeletedMembersCompanion extends UpdateCompanion<SqliteDeletedMemberRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String?> accountId;
  final Value<String?> ownerId;
  final Value<String?> hiraganaFirstName;
  final Value<String?> hiraganaLastName;
  final Value<String?> kanjiFirstName;
  final Value<String?> kanjiLastName;
  final Value<String?> firstName;
  final Value<String?> lastName;
  final Value<String> displayName;
  final Value<String?> type;
  final Value<int?> birthday;
  final Value<String?> gender;
  final Value<String?> email;
  final Value<String?> phoneNumber;
  final Value<int> rowid;
  const DeletedMembersCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.hiraganaFirstName = const Value.absent(),
    this.hiraganaLastName = const Value.absent(),
    this.kanjiFirstName = const Value.absent(),
    this.kanjiLastName = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.type = const Value.absent(),
    this.birthday = const Value.absent(),
    this.gender = const Value.absent(),
    this.email = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedMembersCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    this.accountId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.hiraganaFirstName = const Value.absent(),
    this.hiraganaLastName = const Value.absent(),
    this.kanjiFirstName = const Value.absent(),
    this.kanjiLastName = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    required String displayName,
    this.type = const Value.absent(),
    this.birthday = const Value.absent(),
    this.gender = const Value.absent(),
    this.email = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName);
  static Insertable<SqliteDeletedMemberRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? ownerId,
    Expression<String>? hiraganaFirstName,
    Expression<String>? hiraganaLastName,
    Expression<String>? kanjiFirstName,
    Expression<String>? kanjiLastName,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? displayName,
    Expression<String>? type,
    Expression<int>? birthday,
    Expression<String>? gender,
    Expression<String>? email,
    Expression<String>? phoneNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (ownerId != null) 'owner_id': ownerId,
      if (hiraganaFirstName != null) 'hiragana_first_name': hiraganaFirstName,
      if (hiraganaLastName != null) 'hiragana_last_name': hiraganaLastName,
      if (kanjiFirstName != null) 'kanji_first_name': kanjiFirstName,
      if (kanjiLastName != null) 'kanji_last_name': kanjiLastName,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (displayName != null) 'display_name': displayName,
      if (type != null) 'type': type,
      if (birthday != null) 'birthday': birthday,
      if (gender != null) 'gender': gender,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedMembersCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String?>? accountId,
    Value<String?>? ownerId,
    Value<String?>? hiraganaFirstName,
    Value<String?>? hiraganaLastName,
    Value<String?>? kanjiFirstName,
    Value<String?>? kanjiLastName,
    Value<String?>? firstName,
    Value<String?>? lastName,
    Value<String>? displayName,
    Value<String?>? type,
    Value<int?>? birthday,
    Value<String?>? gender,
    Value<String?>? email,
    Value<String?>? phoneNumber,
    Value<int>? rowid,
  }) {
    return DeletedMembersCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      ownerId: ownerId ?? this.ownerId,
      hiraganaFirstName: hiraganaFirstName ?? this.hiraganaFirstName,
      hiraganaLastName: hiraganaLastName ?? this.hiraganaLastName,
      kanjiFirstName: kanjiFirstName ?? this.kanjiFirstName,
      kanjiLastName: kanjiLastName ?? this.kanjiLastName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      type: type ?? this.type,
      birthday: birthday ?? this.birthday,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (hiraganaFirstName.present) {
      map['hiragana_first_name'] = Variable<String>(hiraganaFirstName.value);
    }
    if (hiraganaLastName.present) {
      map['hiragana_last_name'] = Variable<String>(hiraganaLastName.value);
    }
    if (kanjiFirstName.present) {
      map['kanji_first_name'] = Variable<String>(kanjiFirstName.value);
    }
    if (kanjiLastName.present) {
      map['kanji_last_name'] = Variable<String>(kanjiLastName.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (birthday.present) {
      map['birthday'] = Variable<int>(birthday.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedMembersCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('ownerId: $ownerId, ')
          ..write('hiraganaFirstName: $hiraganaFirstName, ')
          ..write('hiraganaLastName: $hiraganaLastName, ')
          ..write('kanjiFirstName: $kanjiFirstName, ')
          ..write('kanjiLastName: $kanjiLastName, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('displayName: $displayName, ')
          ..write('type: $type, ')
          ..write('birthday: $birthday, ')
          ..write('gender: $gender, ')
          ..write('email: $email, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DeletedGroups extends Table
    with TableInfo<DeletedGroups, SqliteDeletedGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DeletedGroups(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'#4CAF50\'',
    defaultValue: const CustomExpression('\'#4CAF50\''),
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  late final GeneratedColumn<String> textColor = GeneratedColumn<String>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (text_color IS NULL OR(length(text_color) = 7 AND substr(text_color, 1, 1) = \'#\' AND substr(text_color, 2) NOT GLOB \'*[^0-9a-fA-F]*\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    ownerId,
    name,
    memo,
    color,
    textColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteDeletedGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SqliteDeletedGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteDeletedGroupRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_color'],
      ),
    );
  }

  @override
  DeletedGroups createAlias(String alias) {
    return DeletedGroups(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SqliteDeletedGroupRow extends DataClass
    implements Insertable<SqliteDeletedGroupRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String ownerId;
  final String name;
  final String? memo;
  final String color;
  final String? textColor;
  const SqliteDeletedGroupRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.ownerId,
    required this.name,
    this.memo,
    required this.color,
    this.textColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<String>(textColor);
    }
    return map;
  }

  DeletedGroupsCompanion toCompanion(bool nullToAbsent) {
    return DeletedGroupsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      ownerId: Value(ownerId),
      name: Value(name),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      color: Value(color),
      textColor: textColor == null && nullToAbsent
          ? const Value.absent()
          : Value(textColor),
    );
  }

  factory SqliteDeletedGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteDeletedGroupRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      name: serializer.fromJson<String>(json['name']),
      memo: serializer.fromJson<String?>(json['memo']),
      color: serializer.fromJson<String>(json['color']),
      textColor: serializer.fromJson<String?>(json['text_color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'name': serializer.toJson<String>(name),
      'memo': serializer.toJson<String?>(memo),
      'color': serializer.toJson<String>(color),
      'text_color': serializer.toJson<String?>(textColor),
    };
  }

  SqliteDeletedGroupRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? ownerId,
    String? name,
    Value<String?> memo = const Value.absent(),
    String? color,
    Value<String?> textColor = const Value.absent(),
  }) => SqliteDeletedGroupRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    name: name ?? this.name,
    memo: memo.present ? memo.value : this.memo,
    color: color ?? this.color,
    textColor: textColor.present ? textColor.value : this.textColor,
  );
  SqliteDeletedGroupRow copyWithCompanion(DeletedGroupsCompanion data) {
    return SqliteDeletedGroupRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      name: data.name.present ? data.name.value : this.name,
      memo: data.memo.present ? data.memo.value : this.memo,
      color: data.color.present ? data.color.value : this.color,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteDeletedGroupRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('memo: $memo, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    ownerId,
    name,
    memo,
    color,
    textColor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteDeletedGroupRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.name == this.name &&
          other.memo == this.memo &&
          other.color == this.color &&
          other.textColor == this.textColor);
}

class DeletedGroupsCompanion extends UpdateCompanion<SqliteDeletedGroupRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> name;
  final Value<String?> memo;
  final Value<String> color;
  final Value<String?> textColor;
  final Value<int> rowid;
  const DeletedGroupsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.name = const Value.absent(),
    this.memo = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedGroupsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String ownerId,
    required String name,
    this.memo = const Value.absent(),
    this.color = const Value.absent(),
    this.textColor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       name = Value(name);
  static Insertable<SqliteDeletedGroupRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? name,
    Expression<String>? memo,
    Expression<String>? color,
    Expression<String>? textColor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (name != null) 'name': name,
      if (memo != null) 'memo': memo,
      if (color != null) 'color': color,
      if (textColor != null) 'text_color': textColor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedGroupsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? name,
    Value<String?>? memo,
    Value<String>? color,
    Value<String?>? textColor,
    Value<int>? rowid,
  }) {
    return DeletedGroupsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      memo: memo ?? this.memo,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<String>(textColor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedGroupsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('memo: $memo, ')
          ..write('color: $color, ')
          ..write('textColor: $textColor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ShoppingListItems extends Table
    with TableInfo<ShoppingListItems, SqliteShoppingListItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ShoppingListItems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT (CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER))',
    defaultValue: const CustomExpression(
      'CAST(unixepoch(\'subsec\') * 1000000 AS INTEGER)',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) > 0)',
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  late final GeneratedColumn<String> quantity = GeneratedColumn<String>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _isListedMeta = const VerificationMeta(
    'isListed',
  );
  late final GeneratedColumn<int> isListed = GeneratedColumn<int>(
    'is_listed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_listed IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  late final GeneratedColumn<int> purchasedAt = GeneratedColumn<int>(
    'purchased_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (version >= 1)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    groupId,
    name,
    quantity,
    isListed,
    purchasedAt,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SqliteShoppingListItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('is_listed')) {
      context.handle(
        _isListedMeta,
        isListed.isAcceptableOrUnknown(data['is_listed']!, _isListedMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, name},
  ];
  @override
  SqliteShoppingListItemRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SqliteShoppingListItemRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity'],
      )!,
      isListed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_listed'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchased_at'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  ShoppingListItems createAlias(String alias) {
    return ShoppingListItems(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(group_id, name)',
    'CHECK(is_listed = 1 OR purchased_at IS NOT NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SqliteShoppingListItemRow extends DataClass
    implements Insertable<SqliteShoppingListItemRow> {
  final int createdAt;
  final int updatedAt;
  final String id;
  final String groupId;
  final String name;
  final String quantity;
  final int isListed;
  final int? purchasedAt;
  final int version;
  const SqliteShoppingListItemRow({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.groupId,
    required this.name,
    required this.quantity,
    required this.isListed,
    this.purchasedAt,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<String>(quantity);
    map['is_listed'] = Variable<int>(isListed);
    if (!nullToAbsent || purchasedAt != null) {
      map['purchased_at'] = Variable<int>(purchasedAt);
    }
    map['version'] = Variable<int>(version);
    return map;
  }

  ShoppingListItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListItemsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      id: Value(id),
      groupId: Value(groupId),
      name: Value(name),
      quantity: Value(quantity),
      isListed: Value(isListed),
      purchasedAt: purchasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasedAt),
      version: Value(version),
    );
  }

  factory SqliteShoppingListItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SqliteShoppingListItemRow(
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<String>(json['quantity']),
      isListed: serializer.fromJson<int>(json['is_listed']),
      purchasedAt: serializer.fromJson<int?>(json['purchased_at']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<String>(quantity),
      'is_listed': serializer.toJson<int>(isListed),
      'purchased_at': serializer.toJson<int?>(purchasedAt),
      'version': serializer.toJson<int>(version),
    };
  }

  SqliteShoppingListItemRow copyWith({
    int? createdAt,
    int? updatedAt,
    String? id,
    String? groupId,
    String? name,
    String? quantity,
    int? isListed,
    Value<int?> purchasedAt = const Value.absent(),
    int? version,
  }) => SqliteShoppingListItemRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    isListed: isListed ?? this.isListed,
    purchasedAt: purchasedAt.present ? purchasedAt.value : this.purchasedAt,
    version: version ?? this.version,
  );
  SqliteShoppingListItemRow copyWithCompanion(ShoppingListItemsCompanion data) {
    return SqliteShoppingListItemRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      isListed: data.isListed.present ? data.isListed.value : this.isListed,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SqliteShoppingListItemRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('isListed: $isListed, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    id,
    groupId,
    name,
    quantity,
    isListed,
    purchasedAt,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SqliteShoppingListItemRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.isListed == this.isListed &&
          other.purchasedAt == this.purchasedAt &&
          other.version == this.version);
}

class ShoppingListItemsCompanion
    extends UpdateCompanion<SqliteShoppingListItemRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> name;
  final Value<String> quantity;
  final Value<int> isListed;
  final Value<int?> purchasedAt;
  final Value<int> version;
  final Value<int> rowid;
  const ShoppingListItemsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.isListed = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingListItemsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String id,
    required String groupId,
    required String name,
    this.quantity = const Value.absent(),
    this.isListed = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    required int version,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       version = Value(version);
  static Insertable<SqliteShoppingListItemRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? name,
    Expression<String>? quantity,
    Expression<int>? isListed,
    Expression<int>? purchasedAt,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (isListed != null) 'is_listed': isListed,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingListItemsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? name,
    Value<String>? quantity,
    Value<int>? isListed,
    Value<int?>? purchasedAt,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return ShoppingListItemsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isListed: isListed ?? this.isListed,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(quantity.value);
    }
    if (isListed.present) {
      map['is_listed'] = Variable<int>(isListed.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<int>(purchasedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListItemsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('isListed: $isListed, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$OfflineDatabase extends GeneratedDatabase {
  _$OfflineDatabase(QueryExecutor e) : super(e);
  late final Members members = Members(this);
  late final Index membersOwnerIdIdx = Index(
    'members_owner_id_idx',
    'CREATE INDEX members_owner_id_idx ON members (owner_id)',
  );
  late final Groups groups = Groups(this);
  late final Index groupsOwnerIdIdx = Index(
    'groups_owner_id_idx',
    'CREATE INDEX groups_owner_id_idx ON "groups" (owner_id)',
  );
  late final GroupMembers groupMembers = GroupMembers(this);
  late final Index groupMembersGroupIdIdx = Index(
    'group_members_group_id_idx',
    'CREATE INDEX group_members_group_id_idx ON group_members (group_id, order_index)',
  );
  late final Index groupMembersMemberIdIdx = Index(
    'group_members_member_id_idx',
    'CREATE INDEX group_members_member_id_idx ON group_members (member_id, order_index)',
  );
  late final TripEntries tripEntries = TripEntries(this);
  late final Index tripEntriesGroupIdIdx = Index(
    'trip_entries_group_id_idx',
    'CREATE INDEX trip_entries_group_id_idx ON trip_entries (group_id, year)',
  );
  late final Tasks tasks = Tasks(this);
  late final Index tasksTripIdIdx = Index(
    'tasks_trip_id_idx',
    'CREATE INDEX tasks_trip_id_idx ON tasks (trip_id, order_index)',
  );
  late final Index tasksAssignedMemberIdIdx = Index(
    'tasks_assigned_member_id_idx',
    'CREATE INDEX tasks_assigned_member_id_idx ON tasks (assigned_member_id, order_index)',
  );
  late final Index tasksParentTaskIdIdx = Index(
    'tasks_parent_task_id_idx',
    'CREATE INDEX tasks_parent_task_id_idx ON tasks (parent_task_id, order_index)',
  );
  late final ItineraryItems itineraryItems = ItineraryItems(this);
  late final Index itineraryItemsStartIdx = Index(
    'itinerary_items_start_idx',
    'CREATE INDEX itinerary_items_start_idx ON itinerary_items (start_date_time)',
  );
  late final Index itineraryItemsTripIdIdx = Index(
    'itinerary_items_trip_id_idx',
    'CREATE INDEX itinerary_items_trip_id_idx ON itinerary_items (trip_id, start_date_time)',
  );
  late final MemberEvents memberEvents = MemberEvents(this);
  late final GroupEvents groupEvents = GroupEvents(this);
  late final DvcPointContracts dvcPointContracts = DvcPointContracts(this);
  late final DvcLimitedPoints dvcLimitedPoints = DvcLimitedPoints(this);
  late final DvcPointUsages dvcPointUsages = DvcPointUsages(this);
  late final Index groupEventsGroupYearIdx = Index(
    'group_events_group_year_idx',
    'CREATE INDEX group_events_group_year_idx ON group_events (group_id, year)',
  );
  late final Index dvcPointContractsGroupStartIdx = Index(
    'dvc_point_contracts_group_start_idx',
    'CREATE INDEX dvc_point_contracts_group_start_idx ON dvc_point_contracts (group_id, contract_start_year_month)',
  );
  late final Index dvcLimitedPointsContractIdx = Index(
    'dvc_limited_points_contract_idx',
    'CREATE INDEX dvc_limited_points_contract_idx ON dvc_limited_points (contract_id)',
  );
  late final Index dvcPointUsagesContractIdx = Index(
    'dvc_point_usages_contract_idx',
    'CREATE INDEX dvc_point_usages_contract_idx ON dvc_point_usages (contract_id)',
  );
  late final Index dvcLimitedPointsGroupStartIdx = Index(
    'dvc_limited_points_group_start_idx',
    'CREATE INDEX dvc_limited_points_group_start_idx ON dvc_limited_points (group_id, start_year_month)',
  );
  late final Index dvcPointUsagesGroupMonthIdx = Index(
    'dvc_point_usages_group_month_idx',
    'CREATE INDEX dvc_point_usages_group_month_idx ON dvc_point_usages (group_id, usage_year_month)',
  );
  late final CalendarLabels calendarLabels = CalendarLabels(this);
  late final Index calendarLabelsGroupIdx = Index(
    'calendar_labels_group_idx',
    'CREATE INDEX calendar_labels_group_idx ON calendar_labels (group_id)',
  );
  late final CalendarEvents calendarEvents = CalendarEvents(this);
  late final Index calendarEventsGroupStartIdx = Index(
    'calendar_events_group_start_idx',
    'CREATE INDEX calendar_events_group_start_idx ON calendar_events (group_id, start_date_time)',
  );
  late final Index calendarEventsLabelIdx = Index(
    'calendar_events_label_idx',
    'CREATE INDEX calendar_events_label_idx ON calendar_events (label_id)',
  );
  late final CalendarEventOverrides calendarEventOverrides =
      CalendarEventOverrides(this);
  late final Index calendarOverridesGroupPeriodIdx = Index(
    'calendar_overrides_group_period_idx',
    'CREATE INDEX calendar_overrides_group_period_idx ON calendar_event_overrides (group_id, original_end_date_time, original_start_date_time)',
  );
  late final DeletedMembers deletedMembers = DeletedMembers(this);
  late final DeletedGroups deletedGroups = DeletedGroups(this);
  late final ShoppingListItems shoppingListItems = ShoppingListItems(this);
  late final Index shoppingListPurchaseHistory = Index(
    'shopping_list_purchase_history',
    'CREATE INDEX shopping_list_purchase_history ON shopping_list_items (group_id, purchased_at DESC, id DESC)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    members,
    membersOwnerIdIdx,
    groups,
    groupsOwnerIdIdx,
    groupMembers,
    groupMembersGroupIdIdx,
    groupMembersMemberIdIdx,
    tripEntries,
    tripEntriesGroupIdIdx,
    tasks,
    tasksTripIdIdx,
    tasksAssignedMemberIdIdx,
    tasksParentTaskIdIdx,
    itineraryItems,
    itineraryItemsStartIdx,
    itineraryItemsTripIdIdx,
    memberEvents,
    groupEvents,
    dvcPointContracts,
    dvcLimitedPoints,
    dvcPointUsages,
    groupEventsGroupYearIdx,
    dvcPointContractsGroupStartIdx,
    dvcLimitedPointsContractIdx,
    dvcPointUsagesContractIdx,
    dvcLimitedPointsGroupStartIdx,
    dvcPointUsagesGroupMonthIdx,
    calendarLabels,
    calendarLabelsGroupIdx,
    calendarEvents,
    calendarEventsGroupStartIdx,
    calendarEventsLabelIdx,
    calendarEventOverrides,
    calendarOverridesGroupPeriodIdx,
    deletedMembers,
    deletedGroups,
    shoppingListItems,
    shoppingListPurchaseHistory,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'calendar_events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('calendar_event_overrides', kind: UpdateKind.delete),
      ],
    ),
  ]);
}
