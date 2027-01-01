// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fullName,
    phone,
    email,
    passwordHash,
    role,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String fullName;
  final String phone;
  final String email;
  final String passwordHash;
  final String role;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['full_name'] = Variable<String>(fullName);
    map['phone'] = Variable<String>(phone);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['role'] = Variable<String>(role);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      fullName: Value(fullName),
      phone: Value(phone),
      email: Value(email),
      passwordHash: Value(passwordHash),
      role: Value(role),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String>(json['phone']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      role: serializer.fromJson<String>(json['role']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String>(phone),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'role': serializer.toJson<String>(role),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    int? id,
    String? fullName,
    String? phone,
    String? email,
    String? passwordHash,
    String? role,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    role: role ?? this.role,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fullName, phone, email, passwordHash, role, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.role == this.role &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> fullName;
  final Value<String> phone;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<String> role;
  final Value<DateTime> createdAt;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String fullName,
    required String phone,
    required String email,
    required String passwordHash,
    required String role,
    this.createdAt = const Value.absent(),
  }) : fullName = Value(fullName),
       phone = Value(phone),
       email = Value(email),
       passwordHash = Value(passwordHash),
       role = Value(role);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<String>? role,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (role != null) 'role': role,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? fullName,
    Value<String>? phone,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<String>? role,
    Value<DateTime>? createdAt,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _batchNumberMeta = const VerificationMeta(
    'batchNumber',
  );
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicineNameMeta = const VerificationMeta(
    'medicineName',
  );
  @override
  late final GeneratedColumn<String> medicineName = GeneratedColumn<String>(
    'medicine_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
    'supplier_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  @override
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
    'supplier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _supplyDateMeta = const VerificationMeta(
    'supplyDate',
  );
  @override
  late final GeneratedColumn<DateTime> supplyDate = GeneratedColumn<DateTime>(
    'supply_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mfgDateMeta = const VerificationMeta(
    'mfgDate',
  );
  @override
  late final GeneratedColumn<DateTime> mfgDate = GeneratedColumn<DateTime>(
    'mfg_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertStatusMeta = const VerificationMeta(
    'alertStatus',
  );
  @override
  late final GeneratedColumn<String> alertStatus = GeneratedColumn<String>(
    'alert_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchNumber,
    medicineName,
    manufacturer,
    supplierId,
    supplier,
    quantity,
    supplyDate,
    mfgDate,
    expiryDate,
    alertStatus,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('batch_number')) {
      context.handle(
        _batchNumberMeta,
        batchNumber.isAcceptableOrUnknown(
          data['batch_number']!,
          _batchNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_batchNumberMeta);
    }
    if (data.containsKey('medicine_name')) {
      context.handle(
        _medicineNameMeta,
        medicineName.isAcceptableOrUnknown(
          data['medicine_name']!,
          _medicineNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicineNameMeta);
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('supply_date')) {
      context.handle(
        _supplyDateMeta,
        supplyDate.isAcceptableOrUnknown(data['supply_date']!, _supplyDateMeta),
      );
    }
    if (data.containsKey('mfg_date')) {
      context.handle(
        _mfgDateMeta,
        mfgDate.isAcceptableOrUnknown(data['mfg_date']!, _mfgDateMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('alert_status')) {
      context.handle(
        _alertStatusMeta,
        alertStatus.isAcceptableOrUnknown(
          data['alert_status']!,
          _alertStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_alertStatusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      batchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_number'],
      )!,
      medicineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_name'],
      )!,
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplier_id'],
      ),
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      supplyDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}supply_date'],
      ),
      mfgDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mfg_date'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      ),
      alertStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final int id;
  final String batchNumber;
  final String medicineName;
  final String manufacturer;
  final int? supplierId;
  final String supplier;
  final int quantity;
  final DateTime? supplyDate;
  final DateTime? mfgDate;
  final DateTime? expiryDate;
  final String alertStatus;
  final String? notes;
  final DateTime createdAt;
  const Purchase({
    required this.id,
    required this.batchNumber,
    required this.medicineName,
    required this.manufacturer,
    this.supplierId,
    required this.supplier,
    required this.quantity,
    this.supplyDate,
    this.mfgDate,
    this.expiryDate,
    required this.alertStatus,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['batch_number'] = Variable<String>(batchNumber);
    map['medicine_name'] = Variable<String>(medicineName);
    map['manufacturer'] = Variable<String>(manufacturer);
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<int>(supplierId);
    }
    map['supplier'] = Variable<String>(supplier);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || supplyDate != null) {
      map['supply_date'] = Variable<DateTime>(supplyDate);
    }
    if (!nullToAbsent || mfgDate != null) {
      map['mfg_date'] = Variable<DateTime>(mfgDate);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['alert_status'] = Variable<String>(alertStatus);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      batchNumber: Value(batchNumber),
      medicineName: Value(medicineName),
      manufacturer: Value(manufacturer),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      supplier: Value(supplier),
      quantity: Value(quantity),
      supplyDate: supplyDate == null && nullToAbsent
          ? const Value.absent()
          : Value(supplyDate),
      mfgDate: mfgDate == null && nullToAbsent
          ? const Value.absent()
          : Value(mfgDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      alertStatus: Value(alertStatus),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      id: serializer.fromJson<int>(json['id']),
      batchNumber: serializer.fromJson<String>(json['batchNumber']),
      medicineName: serializer.fromJson<String>(json['medicineName']),
      manufacturer: serializer.fromJson<String>(json['manufacturer']),
      supplierId: serializer.fromJson<int?>(json['supplierId']),
      supplier: serializer.fromJson<String>(json['supplier']),
      quantity: serializer.fromJson<int>(json['quantity']),
      supplyDate: serializer.fromJson<DateTime?>(json['supplyDate']),
      mfgDate: serializer.fromJson<DateTime?>(json['mfgDate']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      alertStatus: serializer.fromJson<String>(json['alertStatus']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'batchNumber': serializer.toJson<String>(batchNumber),
      'medicineName': serializer.toJson<String>(medicineName),
      'manufacturer': serializer.toJson<String>(manufacturer),
      'supplierId': serializer.toJson<int?>(supplierId),
      'supplier': serializer.toJson<String>(supplier),
      'quantity': serializer.toJson<int>(quantity),
      'supplyDate': serializer.toJson<DateTime?>(supplyDate),
      'mfgDate': serializer.toJson<DateTime?>(mfgDate),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'alertStatus': serializer.toJson<String>(alertStatus),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Purchase copyWith({
    int? id,
    String? batchNumber,
    String? medicineName,
    String? manufacturer,
    Value<int?> supplierId = const Value.absent(),
    String? supplier,
    int? quantity,
    Value<DateTime?> supplyDate = const Value.absent(),
    Value<DateTime?> mfgDate = const Value.absent(),
    Value<DateTime?> expiryDate = const Value.absent(),
    String? alertStatus,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => Purchase(
    id: id ?? this.id,
    batchNumber: batchNumber ?? this.batchNumber,
    medicineName: medicineName ?? this.medicineName,
    manufacturer: manufacturer ?? this.manufacturer,
    supplierId: supplierId.present ? supplierId.value : this.supplierId,
    supplier: supplier ?? this.supplier,
    quantity: quantity ?? this.quantity,
    supplyDate: supplyDate.present ? supplyDate.value : this.supplyDate,
    mfgDate: mfgDate.present ? mfgDate.value : this.mfgDate,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    alertStatus: alertStatus ?? this.alertStatus,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      id: data.id.present ? data.id.value : this.id,
      batchNumber: data.batchNumber.present
          ? data.batchNumber.value
          : this.batchNumber,
      medicineName: data.medicineName.present
          ? data.medicineName.value
          : this.medicineName,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      supplyDate: data.supplyDate.present
          ? data.supplyDate.value
          : this.supplyDate,
      mfgDate: data.mfgDate.present ? data.mfgDate.value : this.mfgDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      alertStatus: data.alertStatus.present
          ? data.alertStatus.value
          : this.alertStatus,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('id: $id, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('medicineName: $medicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplier: $supplier, ')
          ..write('quantity: $quantity, ')
          ..write('supplyDate: $supplyDate, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('alertStatus: $alertStatus, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchNumber,
    medicineName,
    manufacturer,
    supplierId,
    supplier,
    quantity,
    supplyDate,
    mfgDate,
    expiryDate,
    alertStatus,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.id == this.id &&
          other.batchNumber == this.batchNumber &&
          other.medicineName == this.medicineName &&
          other.manufacturer == this.manufacturer &&
          other.supplierId == this.supplierId &&
          other.supplier == this.supplier &&
          other.quantity == this.quantity &&
          other.supplyDate == this.supplyDate &&
          other.mfgDate == this.mfgDate &&
          other.expiryDate == this.expiryDate &&
          other.alertStatus == this.alertStatus &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<int> id;
  final Value<String> batchNumber;
  final Value<String> medicineName;
  final Value<String> manufacturer;
  final Value<int?> supplierId;
  final Value<String> supplier;
  final Value<int> quantity;
  final Value<DateTime?> supplyDate;
  final Value<DateTime?> mfgDate;
  final Value<DateTime?> expiryDate;
  final Value<String> alertStatus;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.medicineName = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplier = const Value.absent(),
    this.quantity = const Value.absent(),
    this.supplyDate = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.alertStatus = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PurchasesCompanion.insert({
    this.id = const Value.absent(),
    required String batchNumber,
    required String medicineName,
    this.manufacturer = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplier = const Value.absent(),
    this.quantity = const Value.absent(),
    this.supplyDate = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    required String alertStatus,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : batchNumber = Value(batchNumber),
       medicineName = Value(medicineName),
       alertStatus = Value(alertStatus);
  static Insertable<Purchase> custom({
    Expression<int>? id,
    Expression<String>? batchNumber,
    Expression<String>? medicineName,
    Expression<String>? manufacturer,
    Expression<int>? supplierId,
    Expression<String>? supplier,
    Expression<int>? quantity,
    Expression<DateTime>? supplyDate,
    Expression<DateTime>? mfgDate,
    Expression<DateTime>? expiryDate,
    Expression<String>? alertStatus,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (medicineName != null) 'medicine_name': medicineName,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplier != null) 'supplier': supplier,
      if (quantity != null) 'quantity': quantity,
      if (supplyDate != null) 'supply_date': supplyDate,
      if (mfgDate != null) 'mfg_date': mfgDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (alertStatus != null) 'alert_status': alertStatus,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PurchasesCompanion copyWith({
    Value<int>? id,
    Value<String>? batchNumber,
    Value<String>? medicineName,
    Value<String>? manufacturer,
    Value<int?>? supplierId,
    Value<String>? supplier,
    Value<int>? quantity,
    Value<DateTime?>? supplyDate,
    Value<DateTime?>? mfgDate,
    Value<DateTime?>? expiryDate,
    Value<String>? alertStatus,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      batchNumber: batchNumber ?? this.batchNumber,
      medicineName: medicineName ?? this.medicineName,
      manufacturer: manufacturer ?? this.manufacturer,
      supplierId: supplierId ?? this.supplierId,
      supplier: supplier ?? this.supplier,
      quantity: quantity ?? this.quantity,
      supplyDate: supplyDate ?? this.supplyDate,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      alertStatus: alertStatus ?? this.alertStatus,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (medicineName.present) {
      map['medicine_name'] = Variable<String>(medicineName.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<int>(supplierId.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (supplyDate.present) {
      map['supply_date'] = Variable<DateTime>(supplyDate.value);
    }
    if (mfgDate.present) {
      map['mfg_date'] = Variable<DateTime>(mfgDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (alertStatus.present) {
      map['alert_status'] = Variable<String>(alertStatus.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('medicineName: $medicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplier: $supplier, ')
          ..write('quantity: $quantity, ')
          ..write('supplyDate: $supplyDate, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('alertStatus: $alertStatus, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SuppliersTable extends Suppliers
    with TableInfo<$SuppliersTable, Supplier> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuppliersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    address,
    referenceId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suppliers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supplier> instance, {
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
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supplier map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supplier(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SuppliersTable createAlias(String alias) {
    return $SuppliersTable(attachedDatabase, alias);
  }
}

class Supplier extends DataClass implements Insertable<Supplier> {
  final int id;
  final String name;
  final String phone;
  final String address;
  final String referenceId;
  final DateTime createdAt;
  const Supplier({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.referenceId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['address'] = Variable<String>(address);
    map['reference_id'] = Variable<String>(referenceId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SuppliersCompanion toCompanion(bool nullToAbsent) {
    return SuppliersCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      address: Value(address),
      referenceId: Value(referenceId),
      createdAt: Value(createdAt),
    );
  }

  factory Supplier.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supplier(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      address: serializer.fromJson<String>(json['address']),
      referenceId: serializer.fromJson<String>(json['referenceId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'address': serializer.toJson<String>(address),
      'referenceId': serializer.toJson<String>(referenceId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Supplier copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? referenceId,
    DateTime? createdAt,
  }) => Supplier(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    referenceId: referenceId ?? this.referenceId,
    createdAt: createdAt ?? this.createdAt,
  );
  Supplier copyWithCompanion(SuppliersCompanion data) {
    return Supplier(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      address: data.address.present ? data.address.value : this.address,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supplier(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('address: $address, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, phone, address, referenceId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supplier &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.address == this.address &&
          other.referenceId == this.referenceId &&
          other.createdAt == this.createdAt);
}

class SuppliersCompanion extends UpdateCompanion<Supplier> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> address;
  final Value<String> referenceId;
  final Value<DateTime> createdAt;
  const SuppliersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.address = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SuppliersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.phone = const Value.absent(),
    this.address = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Supplier> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? address,
    Expression<String>? referenceId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (referenceId != null) 'reference_id': referenceId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SuppliersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? address,
    Value<String>? referenceId,
    Value<DateTime>? createdAt,
  }) {
    return SuppliersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      referenceId: referenceId ?? this.referenceId,
      createdAt: createdAt ?? this.createdAt,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuppliersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('address: $address, ')
          ..write('referenceId: $referenceId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MedicineAlertsTable extends MedicineAlerts
    with TableInfo<$MedicineAlertsTable, MedicineAlert> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicineAlertsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _alertKeyMeta = const VerificationMeta(
    'alertKey',
  );
  @override
  late final GeneratedColumn<String> alertKey = GeneratedColumn<String>(
    'alert_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _medicineNameMeta = const VerificationMeta(
    'medicineName',
  );
  @override
  late final GeneratedColumn<String> medicineName = GeneratedColumn<String>(
    'medicine_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedMedicineNameMeta =
      const VerificationMeta('normalizedMedicineName');
  @override
  late final GeneratedColumn<String> normalizedMedicineName =
      GeneratedColumn<String>(
        'normalized_medicine_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _normalizedManufacturerMeta =
      const VerificationMeta('normalizedManufacturer');
  @override
  late final GeneratedColumn<String> normalizedManufacturer =
      GeneratedColumn<String>(
        'normalized_manufacturer',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _batchNumberMeta = const VerificationMeta(
    'batchNumber',
  );
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedBatchNumberMeta =
      const VerificationMeta('normalizedBatchNumber');
  @override
  late final GeneratedColumn<String> normalizedBatchNumber =
      GeneratedColumn<String>(
        'normalized_batch_number',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _mfgDateMeta = const VerificationMeta(
    'mfgDate',
  );
  @override
  late final GeneratedColumn<String> mfgDate = GeneratedColumn<String>(
    'mfg_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertTypeMeta = const VerificationMeta(
    'alertType',
  );
  @override
  late final GeneratedColumn<String> alertType = GeneratedColumn<String>(
    'alert_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordStatusMeta = const VerificationMeta(
    'recordStatus',
  );
  @override
  late final GeneratedColumn<String> recordStatus = GeneratedColumn<String>(
    'record_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sample'),
  );
  static const VerificationMeta _alertDateMeta = const VerificationMeta(
    'alertDate',
  );
  @override
  late final GeneratedColumn<String> alertDate = GeneratedColumn<String>(
    'alert_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _datasetMonthMeta = const VerificationMeta(
    'datasetMonth',
  );
  @override
  late final GeneratedColumn<String> datasetMonth = GeneratedColumn<String>(
    'dataset_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceDocumentMeta = const VerificationMeta(
    'sourceDocument',
  );
  @override
  late final GeneratedColumn<String> sourceDocument = GeneratedColumn<String>(
    'source_document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceDocumentUrlMeta = const VerificationMeta(
    'sourceDocumentUrl',
  );
  @override
  late final GeneratedColumn<String> sourceDocumentUrl =
      GeneratedColumn<String>(
        'source_document_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceOrganisationMeta =
      const VerificationMeta('sourceOrganisation');
  @override
  late final GeneratedColumn<String> sourceOrganisation =
      GeneratedColumn<String>(
        'source_organisation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('Unknown'),
      );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _additionalInfoMeta = const VerificationMeta(
    'additionalInfo',
  );
  @override
  late final GeneratedColumn<String> additionalInfo = GeneratedColumn<String>(
    'additional_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allergyFlagMeta = const VerificationMeta(
    'allergyFlag',
  );
  @override
  late final GeneratedColumn<String> allergyFlag = GeneratedColumn<String>(
    'allergy_flag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('None'),
  );
  static const VerificationMeta _datasetVersionMeta = const VerificationMeta(
    'datasetVersion',
  );
  @override
  late final GeneratedColumn<String> datasetVersion = GeneratedColumn<String>(
    'dataset_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSampleDataMeta = const VerificationMeta(
    'isSampleData',
  );
  @override
  late final GeneratedColumn<bool> isSampleData = GeneratedColumn<bool>(
    'is_sample_data',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sample_data" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    alertKey,
    medicineName,
    normalizedMedicineName,
    manufacturer,
    normalizedManufacturer,
    batchNumber,
    normalizedBatchNumber,
    mfgDate,
    expiryDate,
    alertType,
    recordStatus,
    alertDate,
    datasetMonth,
    sourceDocument,
    sourceDocumentUrl,
    sourceOrganisation,
    state,
    additionalInfo,
    allergyFlag,
    datasetVersion,
    isSampleData,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicine_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicineAlert> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('alert_key')) {
      context.handle(
        _alertKeyMeta,
        alertKey.isAcceptableOrUnknown(data['alert_key']!, _alertKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_alertKeyMeta);
    }
    if (data.containsKey('medicine_name')) {
      context.handle(
        _medicineNameMeta,
        medicineName.isAcceptableOrUnknown(
          data['medicine_name']!,
          _medicineNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicineNameMeta);
    }
    if (data.containsKey('normalized_medicine_name')) {
      context.handle(
        _normalizedMedicineNameMeta,
        normalizedMedicineName.isAcceptableOrUnknown(
          data['normalized_medicine_name']!,
          _normalizedMedicineNameMeta,
        ),
      );
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    if (data.containsKey('normalized_manufacturer')) {
      context.handle(
        _normalizedManufacturerMeta,
        normalizedManufacturer.isAcceptableOrUnknown(
          data['normalized_manufacturer']!,
          _normalizedManufacturerMeta,
        ),
      );
    }
    if (data.containsKey('batch_number')) {
      context.handle(
        _batchNumberMeta,
        batchNumber.isAcceptableOrUnknown(
          data['batch_number']!,
          _batchNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_batchNumberMeta);
    }
    if (data.containsKey('normalized_batch_number')) {
      context.handle(
        _normalizedBatchNumberMeta,
        normalizedBatchNumber.isAcceptableOrUnknown(
          data['normalized_batch_number']!,
          _normalizedBatchNumberMeta,
        ),
      );
    }
    if (data.containsKey('mfg_date')) {
      context.handle(
        _mfgDateMeta,
        mfgDate.isAcceptableOrUnknown(data['mfg_date']!, _mfgDateMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('alert_type')) {
      context.handle(
        _alertTypeMeta,
        alertType.isAcceptableOrUnknown(data['alert_type']!, _alertTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_alertTypeMeta);
    }
    if (data.containsKey('record_status')) {
      context.handle(
        _recordStatusMeta,
        recordStatus.isAcceptableOrUnknown(
          data['record_status']!,
          _recordStatusMeta,
        ),
      );
    }
    if (data.containsKey('alert_date')) {
      context.handle(
        _alertDateMeta,
        alertDate.isAcceptableOrUnknown(data['alert_date']!, _alertDateMeta),
      );
    } else if (isInserting) {
      context.missing(_alertDateMeta);
    }
    if (data.containsKey('dataset_month')) {
      context.handle(
        _datasetMonthMeta,
        datasetMonth.isAcceptableOrUnknown(
          data['dataset_month']!,
          _datasetMonthMeta,
        ),
      );
    }
    if (data.containsKey('source_document')) {
      context.handle(
        _sourceDocumentMeta,
        sourceDocument.isAcceptableOrUnknown(
          data['source_document']!,
          _sourceDocumentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceDocumentMeta);
    }
    if (data.containsKey('source_document_url')) {
      context.handle(
        _sourceDocumentUrlMeta,
        sourceDocumentUrl.isAcceptableOrUnknown(
          data['source_document_url']!,
          _sourceDocumentUrlMeta,
        ),
      );
    }
    if (data.containsKey('source_organisation')) {
      context.handle(
        _sourceOrganisationMeta,
        sourceOrganisation.isAcceptableOrUnknown(
          data['source_organisation']!,
          _sourceOrganisationMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('additional_info')) {
      context.handle(
        _additionalInfoMeta,
        additionalInfo.isAcceptableOrUnknown(
          data['additional_info']!,
          _additionalInfoMeta,
        ),
      );
    }
    if (data.containsKey('allergy_flag')) {
      context.handle(
        _allergyFlagMeta,
        allergyFlag.isAcceptableOrUnknown(
          data['allergy_flag']!,
          _allergyFlagMeta,
        ),
      );
    }
    if (data.containsKey('dataset_version')) {
      context.handle(
        _datasetVersionMeta,
        datasetVersion.isAcceptableOrUnknown(
          data['dataset_version']!,
          _datasetVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_datasetVersionMeta);
    }
    if (data.containsKey('is_sample_data')) {
      context.handle(
        _isSampleDataMeta,
        isSampleData.isAcceptableOrUnknown(
          data['is_sample_data']!,
          _isSampleDataMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicineAlert map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicineAlert(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      alertKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_key'],
      )!,
      medicineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_name'],
      )!,
      normalizedMedicineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_medicine_name'],
      )!,
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      )!,
      normalizedManufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_manufacturer'],
      )!,
      batchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_number'],
      )!,
      normalizedBatchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_batch_number'],
      )!,
      mfgDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mfg_date'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      alertType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_type'],
      )!,
      recordStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_status'],
      )!,
      alertDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_date'],
      )!,
      datasetMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_month'],
      )!,
      sourceDocument: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_document'],
      )!,
      sourceDocumentUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_document_url'],
      ),
      sourceOrganisation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_organisation'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      ),
      additionalInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}additional_info'],
      ),
      allergyFlag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergy_flag'],
      )!,
      datasetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_version'],
      )!,
      isSampleData: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sample_data'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MedicineAlertsTable createAlias(String alias) {
    return $MedicineAlertsTable(attachedDatabase, alias);
  }
}

class MedicineAlert extends DataClass implements Insertable<MedicineAlert> {
  final int id;
  final String alertKey;
  final String medicineName;
  final String normalizedMedicineName;
  final String manufacturer;
  final String normalizedManufacturer;
  final String batchNumber;
  final String normalizedBatchNumber;
  final String? mfgDate;
  final String? expiryDate;

  /// Alert category such as `NSQ`, `Spurious`, `Misbranded`, or `NSQ (Sample)`.
  final String alertType;

  /// Record verification/completeness state: `official`, `incomplete_review`,
  /// or `sample`.
  final String recordStatus;

  /// Publication date string (e.g. `2026-11-15` or `2026-11`).
  final String alertDate;

  /// Month covered by this alert record (`YYYY-MM`) for multi-month tracking.
  final String datasetMonth;
  final String sourceDocument;
  final String? sourceDocumentUrl;
  final String sourceOrganisation;
  final String? state;
  final String? additionalInfo;
  final String allergyFlag;
  final String datasetVersion;
  final bool isSampleData;
  final DateTime updatedAt;
  const MedicineAlert({
    required this.id,
    required this.alertKey,
    required this.medicineName,
    required this.normalizedMedicineName,
    required this.manufacturer,
    required this.normalizedManufacturer,
    required this.batchNumber,
    required this.normalizedBatchNumber,
    this.mfgDate,
    this.expiryDate,
    required this.alertType,
    required this.recordStatus,
    required this.alertDate,
    required this.datasetMonth,
    required this.sourceDocument,
    this.sourceDocumentUrl,
    required this.sourceOrganisation,
    this.state,
    this.additionalInfo,
    required this.allergyFlag,
    required this.datasetVersion,
    required this.isSampleData,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['alert_key'] = Variable<String>(alertKey);
    map['medicine_name'] = Variable<String>(medicineName);
    map['normalized_medicine_name'] = Variable<String>(normalizedMedicineName);
    map['manufacturer'] = Variable<String>(manufacturer);
    map['normalized_manufacturer'] = Variable<String>(normalizedManufacturer);
    map['batch_number'] = Variable<String>(batchNumber);
    map['normalized_batch_number'] = Variable<String>(normalizedBatchNumber);
    if (!nullToAbsent || mfgDate != null) {
      map['mfg_date'] = Variable<String>(mfgDate);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    map['alert_type'] = Variable<String>(alertType);
    map['record_status'] = Variable<String>(recordStatus);
    map['alert_date'] = Variable<String>(alertDate);
    map['dataset_month'] = Variable<String>(datasetMonth);
    map['source_document'] = Variable<String>(sourceDocument);
    if (!nullToAbsent || sourceDocumentUrl != null) {
      map['source_document_url'] = Variable<String>(sourceDocumentUrl);
    }
    map['source_organisation'] = Variable<String>(sourceOrganisation);
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || additionalInfo != null) {
      map['additional_info'] = Variable<String>(additionalInfo);
    }
    map['allergy_flag'] = Variable<String>(allergyFlag);
    map['dataset_version'] = Variable<String>(datasetVersion);
    map['is_sample_data'] = Variable<bool>(isSampleData);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MedicineAlertsCompanion toCompanion(bool nullToAbsent) {
    return MedicineAlertsCompanion(
      id: Value(id),
      alertKey: Value(alertKey),
      medicineName: Value(medicineName),
      normalizedMedicineName: Value(normalizedMedicineName),
      manufacturer: Value(manufacturer),
      normalizedManufacturer: Value(normalizedManufacturer),
      batchNumber: Value(batchNumber),
      normalizedBatchNumber: Value(normalizedBatchNumber),
      mfgDate: mfgDate == null && nullToAbsent
          ? const Value.absent()
          : Value(mfgDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      alertType: Value(alertType),
      recordStatus: Value(recordStatus),
      alertDate: Value(alertDate),
      datasetMonth: Value(datasetMonth),
      sourceDocument: Value(sourceDocument),
      sourceDocumentUrl: sourceDocumentUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDocumentUrl),
      sourceOrganisation: Value(sourceOrganisation),
      state: state == null && nullToAbsent
          ? const Value.absent()
          : Value(state),
      additionalInfo: additionalInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(additionalInfo),
      allergyFlag: Value(allergyFlag),
      datasetVersion: Value(datasetVersion),
      isSampleData: Value(isSampleData),
      updatedAt: Value(updatedAt),
    );
  }

  factory MedicineAlert.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicineAlert(
      id: serializer.fromJson<int>(json['id']),
      alertKey: serializer.fromJson<String>(json['alertKey']),
      medicineName: serializer.fromJson<String>(json['medicineName']),
      normalizedMedicineName: serializer.fromJson<String>(
        json['normalizedMedicineName'],
      ),
      manufacturer: serializer.fromJson<String>(json['manufacturer']),
      normalizedManufacturer: serializer.fromJson<String>(
        json['normalizedManufacturer'],
      ),
      batchNumber: serializer.fromJson<String>(json['batchNumber']),
      normalizedBatchNumber: serializer.fromJson<String>(
        json['normalizedBatchNumber'],
      ),
      mfgDate: serializer.fromJson<String?>(json['mfgDate']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      alertType: serializer.fromJson<String>(json['alertType']),
      recordStatus: serializer.fromJson<String>(json['recordStatus']),
      alertDate: serializer.fromJson<String>(json['alertDate']),
      datasetMonth: serializer.fromJson<String>(json['datasetMonth']),
      sourceDocument: serializer.fromJson<String>(json['sourceDocument']),
      sourceDocumentUrl: serializer.fromJson<String?>(
        json['sourceDocumentUrl'],
      ),
      sourceOrganisation: serializer.fromJson<String>(
        json['sourceOrganisation'],
      ),
      state: serializer.fromJson<String?>(json['state']),
      additionalInfo: serializer.fromJson<String?>(json['additionalInfo']),
      allergyFlag: serializer.fromJson<String>(json['allergyFlag']),
      datasetVersion: serializer.fromJson<String>(json['datasetVersion']),
      isSampleData: serializer.fromJson<bool>(json['isSampleData']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'alertKey': serializer.toJson<String>(alertKey),
      'medicineName': serializer.toJson<String>(medicineName),
      'normalizedMedicineName': serializer.toJson<String>(
        normalizedMedicineName,
      ),
      'manufacturer': serializer.toJson<String>(manufacturer),
      'normalizedManufacturer': serializer.toJson<String>(
        normalizedManufacturer,
      ),
      'batchNumber': serializer.toJson<String>(batchNumber),
      'normalizedBatchNumber': serializer.toJson<String>(normalizedBatchNumber),
      'mfgDate': serializer.toJson<String?>(mfgDate),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'alertType': serializer.toJson<String>(alertType),
      'recordStatus': serializer.toJson<String>(recordStatus),
      'alertDate': serializer.toJson<String>(alertDate),
      'datasetMonth': serializer.toJson<String>(datasetMonth),
      'sourceDocument': serializer.toJson<String>(sourceDocument),
      'sourceDocumentUrl': serializer.toJson<String?>(sourceDocumentUrl),
      'sourceOrganisation': serializer.toJson<String>(sourceOrganisation),
      'state': serializer.toJson<String?>(state),
      'additionalInfo': serializer.toJson<String?>(additionalInfo),
      'allergyFlag': serializer.toJson<String>(allergyFlag),
      'datasetVersion': serializer.toJson<String>(datasetVersion),
      'isSampleData': serializer.toJson<bool>(isSampleData),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MedicineAlert copyWith({
    int? id,
    String? alertKey,
    String? medicineName,
    String? normalizedMedicineName,
    String? manufacturer,
    String? normalizedManufacturer,
    String? batchNumber,
    String? normalizedBatchNumber,
    Value<String?> mfgDate = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    String? alertType,
    String? recordStatus,
    String? alertDate,
    String? datasetMonth,
    String? sourceDocument,
    Value<String?> sourceDocumentUrl = const Value.absent(),
    String? sourceOrganisation,
    Value<String?> state = const Value.absent(),
    Value<String?> additionalInfo = const Value.absent(),
    String? allergyFlag,
    String? datasetVersion,
    bool? isSampleData,
    DateTime? updatedAt,
  }) => MedicineAlert(
    id: id ?? this.id,
    alertKey: alertKey ?? this.alertKey,
    medicineName: medicineName ?? this.medicineName,
    normalizedMedicineName:
        normalizedMedicineName ?? this.normalizedMedicineName,
    manufacturer: manufacturer ?? this.manufacturer,
    normalizedManufacturer:
        normalizedManufacturer ?? this.normalizedManufacturer,
    batchNumber: batchNumber ?? this.batchNumber,
    normalizedBatchNumber: normalizedBatchNumber ?? this.normalizedBatchNumber,
    mfgDate: mfgDate.present ? mfgDate.value : this.mfgDate,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    alertType: alertType ?? this.alertType,
    recordStatus: recordStatus ?? this.recordStatus,
    alertDate: alertDate ?? this.alertDate,
    datasetMonth: datasetMonth ?? this.datasetMonth,
    sourceDocument: sourceDocument ?? this.sourceDocument,
    sourceDocumentUrl: sourceDocumentUrl.present
        ? sourceDocumentUrl.value
        : this.sourceDocumentUrl,
    sourceOrganisation: sourceOrganisation ?? this.sourceOrganisation,
    state: state.present ? state.value : this.state,
    additionalInfo: additionalInfo.present
        ? additionalInfo.value
        : this.additionalInfo,
    allergyFlag: allergyFlag ?? this.allergyFlag,
    datasetVersion: datasetVersion ?? this.datasetVersion,
    isSampleData: isSampleData ?? this.isSampleData,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MedicineAlert copyWithCompanion(MedicineAlertsCompanion data) {
    return MedicineAlert(
      id: data.id.present ? data.id.value : this.id,
      alertKey: data.alertKey.present ? data.alertKey.value : this.alertKey,
      medicineName: data.medicineName.present
          ? data.medicineName.value
          : this.medicineName,
      normalizedMedicineName: data.normalizedMedicineName.present
          ? data.normalizedMedicineName.value
          : this.normalizedMedicineName,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      normalizedManufacturer: data.normalizedManufacturer.present
          ? data.normalizedManufacturer.value
          : this.normalizedManufacturer,
      batchNumber: data.batchNumber.present
          ? data.batchNumber.value
          : this.batchNumber,
      normalizedBatchNumber: data.normalizedBatchNumber.present
          ? data.normalizedBatchNumber.value
          : this.normalizedBatchNumber,
      mfgDate: data.mfgDate.present ? data.mfgDate.value : this.mfgDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      alertType: data.alertType.present ? data.alertType.value : this.alertType,
      recordStatus: data.recordStatus.present
          ? data.recordStatus.value
          : this.recordStatus,
      alertDate: data.alertDate.present ? data.alertDate.value : this.alertDate,
      datasetMonth: data.datasetMonth.present
          ? data.datasetMonth.value
          : this.datasetMonth,
      sourceDocument: data.sourceDocument.present
          ? data.sourceDocument.value
          : this.sourceDocument,
      sourceDocumentUrl: data.sourceDocumentUrl.present
          ? data.sourceDocumentUrl.value
          : this.sourceDocumentUrl,
      sourceOrganisation: data.sourceOrganisation.present
          ? data.sourceOrganisation.value
          : this.sourceOrganisation,
      state: data.state.present ? data.state.value : this.state,
      additionalInfo: data.additionalInfo.present
          ? data.additionalInfo.value
          : this.additionalInfo,
      allergyFlag: data.allergyFlag.present
          ? data.allergyFlag.value
          : this.allergyFlag,
      datasetVersion: data.datasetVersion.present
          ? data.datasetVersion.value
          : this.datasetVersion,
      isSampleData: data.isSampleData.present
          ? data.isSampleData.value
          : this.isSampleData,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicineAlert(')
          ..write('id: $id, ')
          ..write('alertKey: $alertKey, ')
          ..write('medicineName: $medicineName, ')
          ..write('normalizedMedicineName: $normalizedMedicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('normalizedManufacturer: $normalizedManufacturer, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('normalizedBatchNumber: $normalizedBatchNumber, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('alertType: $alertType, ')
          ..write('recordStatus: $recordStatus, ')
          ..write('alertDate: $alertDate, ')
          ..write('datasetMonth: $datasetMonth, ')
          ..write('sourceDocument: $sourceDocument, ')
          ..write('sourceDocumentUrl: $sourceDocumentUrl, ')
          ..write('sourceOrganisation: $sourceOrganisation, ')
          ..write('state: $state, ')
          ..write('additionalInfo: $additionalInfo, ')
          ..write('allergyFlag: $allergyFlag, ')
          ..write('datasetVersion: $datasetVersion, ')
          ..write('isSampleData: $isSampleData, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    alertKey,
    medicineName,
    normalizedMedicineName,
    manufacturer,
    normalizedManufacturer,
    batchNumber,
    normalizedBatchNumber,
    mfgDate,
    expiryDate,
    alertType,
    recordStatus,
    alertDate,
    datasetMonth,
    sourceDocument,
    sourceDocumentUrl,
    sourceOrganisation,
    state,
    additionalInfo,
    allergyFlag,
    datasetVersion,
    isSampleData,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicineAlert &&
          other.id == this.id &&
          other.alertKey == this.alertKey &&
          other.medicineName == this.medicineName &&
          other.normalizedMedicineName == this.normalizedMedicineName &&
          other.manufacturer == this.manufacturer &&
          other.normalizedManufacturer == this.normalizedManufacturer &&
          other.batchNumber == this.batchNumber &&
          other.normalizedBatchNumber == this.normalizedBatchNumber &&
          other.mfgDate == this.mfgDate &&
          other.expiryDate == this.expiryDate &&
          other.alertType == this.alertType &&
          other.recordStatus == this.recordStatus &&
          other.alertDate == this.alertDate &&
          other.datasetMonth == this.datasetMonth &&
          other.sourceDocument == this.sourceDocument &&
          other.sourceDocumentUrl == this.sourceDocumentUrl &&
          other.sourceOrganisation == this.sourceOrganisation &&
          other.state == this.state &&
          other.additionalInfo == this.additionalInfo &&
          other.allergyFlag == this.allergyFlag &&
          other.datasetVersion == this.datasetVersion &&
          other.isSampleData == this.isSampleData &&
          other.updatedAt == this.updatedAt);
}

class MedicineAlertsCompanion extends UpdateCompanion<MedicineAlert> {
  final Value<int> id;
  final Value<String> alertKey;
  final Value<String> medicineName;
  final Value<String> normalizedMedicineName;
  final Value<String> manufacturer;
  final Value<String> normalizedManufacturer;
  final Value<String> batchNumber;
  final Value<String> normalizedBatchNumber;
  final Value<String?> mfgDate;
  final Value<String?> expiryDate;
  final Value<String> alertType;
  final Value<String> recordStatus;
  final Value<String> alertDate;
  final Value<String> datasetMonth;
  final Value<String> sourceDocument;
  final Value<String?> sourceDocumentUrl;
  final Value<String> sourceOrganisation;
  final Value<String?> state;
  final Value<String?> additionalInfo;
  final Value<String> allergyFlag;
  final Value<String> datasetVersion;
  final Value<bool> isSampleData;
  final Value<DateTime> updatedAt;
  const MedicineAlertsCompanion({
    this.id = const Value.absent(),
    this.alertKey = const Value.absent(),
    this.medicineName = const Value.absent(),
    this.normalizedMedicineName = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.normalizedManufacturer = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.normalizedBatchNumber = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.alertType = const Value.absent(),
    this.recordStatus = const Value.absent(),
    this.alertDate = const Value.absent(),
    this.datasetMonth = const Value.absent(),
    this.sourceDocument = const Value.absent(),
    this.sourceDocumentUrl = const Value.absent(),
    this.sourceOrganisation = const Value.absent(),
    this.state = const Value.absent(),
    this.additionalInfo = const Value.absent(),
    this.allergyFlag = const Value.absent(),
    this.datasetVersion = const Value.absent(),
    this.isSampleData = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MedicineAlertsCompanion.insert({
    this.id = const Value.absent(),
    required String alertKey,
    required String medicineName,
    this.normalizedMedicineName = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.normalizedManufacturer = const Value.absent(),
    required String batchNumber,
    this.normalizedBatchNumber = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    required String alertType,
    this.recordStatus = const Value.absent(),
    required String alertDate,
    this.datasetMonth = const Value.absent(),
    required String sourceDocument,
    this.sourceDocumentUrl = const Value.absent(),
    this.sourceOrganisation = const Value.absent(),
    this.state = const Value.absent(),
    this.additionalInfo = const Value.absent(),
    this.allergyFlag = const Value.absent(),
    required String datasetVersion,
    this.isSampleData = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : alertKey = Value(alertKey),
       medicineName = Value(medicineName),
       batchNumber = Value(batchNumber),
       alertType = Value(alertType),
       alertDate = Value(alertDate),
       sourceDocument = Value(sourceDocument),
       datasetVersion = Value(datasetVersion);
  static Insertable<MedicineAlert> custom({
    Expression<int>? id,
    Expression<String>? alertKey,
    Expression<String>? medicineName,
    Expression<String>? normalizedMedicineName,
    Expression<String>? manufacturer,
    Expression<String>? normalizedManufacturer,
    Expression<String>? batchNumber,
    Expression<String>? normalizedBatchNumber,
    Expression<String>? mfgDate,
    Expression<String>? expiryDate,
    Expression<String>? alertType,
    Expression<String>? recordStatus,
    Expression<String>? alertDate,
    Expression<String>? datasetMonth,
    Expression<String>? sourceDocument,
    Expression<String>? sourceDocumentUrl,
    Expression<String>? sourceOrganisation,
    Expression<String>? state,
    Expression<String>? additionalInfo,
    Expression<String>? allergyFlag,
    Expression<String>? datasetVersion,
    Expression<bool>? isSampleData,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (alertKey != null) 'alert_key': alertKey,
      if (medicineName != null) 'medicine_name': medicineName,
      if (normalizedMedicineName != null)
        'normalized_medicine_name': normalizedMedicineName,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (normalizedManufacturer != null)
        'normalized_manufacturer': normalizedManufacturer,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (normalizedBatchNumber != null)
        'normalized_batch_number': normalizedBatchNumber,
      if (mfgDate != null) 'mfg_date': mfgDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (alertType != null) 'alert_type': alertType,
      if (recordStatus != null) 'record_status': recordStatus,
      if (alertDate != null) 'alert_date': alertDate,
      if (datasetMonth != null) 'dataset_month': datasetMonth,
      if (sourceDocument != null) 'source_document': sourceDocument,
      if (sourceDocumentUrl != null) 'source_document_url': sourceDocumentUrl,
      if (sourceOrganisation != null) 'source_organisation': sourceOrganisation,
      if (state != null) 'state': state,
      if (additionalInfo != null) 'additional_info': additionalInfo,
      if (allergyFlag != null) 'allergy_flag': allergyFlag,
      if (datasetVersion != null) 'dataset_version': datasetVersion,
      if (isSampleData != null) 'is_sample_data': isSampleData,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MedicineAlertsCompanion copyWith({
    Value<int>? id,
    Value<String>? alertKey,
    Value<String>? medicineName,
    Value<String>? normalizedMedicineName,
    Value<String>? manufacturer,
    Value<String>? normalizedManufacturer,
    Value<String>? batchNumber,
    Value<String>? normalizedBatchNumber,
    Value<String?>? mfgDate,
    Value<String?>? expiryDate,
    Value<String>? alertType,
    Value<String>? recordStatus,
    Value<String>? alertDate,
    Value<String>? datasetMonth,
    Value<String>? sourceDocument,
    Value<String?>? sourceDocumentUrl,
    Value<String>? sourceOrganisation,
    Value<String?>? state,
    Value<String?>? additionalInfo,
    Value<String>? allergyFlag,
    Value<String>? datasetVersion,
    Value<bool>? isSampleData,
    Value<DateTime>? updatedAt,
  }) {
    return MedicineAlertsCompanion(
      id: id ?? this.id,
      alertKey: alertKey ?? this.alertKey,
      medicineName: medicineName ?? this.medicineName,
      normalizedMedicineName:
          normalizedMedicineName ?? this.normalizedMedicineName,
      manufacturer: manufacturer ?? this.manufacturer,
      normalizedManufacturer:
          normalizedManufacturer ?? this.normalizedManufacturer,
      batchNumber: batchNumber ?? this.batchNumber,
      normalizedBatchNumber:
          normalizedBatchNumber ?? this.normalizedBatchNumber,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      alertType: alertType ?? this.alertType,
      recordStatus: recordStatus ?? this.recordStatus,
      alertDate: alertDate ?? this.alertDate,
      datasetMonth: datasetMonth ?? this.datasetMonth,
      sourceDocument: sourceDocument ?? this.sourceDocument,
      sourceDocumentUrl: sourceDocumentUrl ?? this.sourceDocumentUrl,
      sourceOrganisation: sourceOrganisation ?? this.sourceOrganisation,
      state: state ?? this.state,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      allergyFlag: allergyFlag ?? this.allergyFlag,
      datasetVersion: datasetVersion ?? this.datasetVersion,
      isSampleData: isSampleData ?? this.isSampleData,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (alertKey.present) {
      map['alert_key'] = Variable<String>(alertKey.value);
    }
    if (medicineName.present) {
      map['medicine_name'] = Variable<String>(medicineName.value);
    }
    if (normalizedMedicineName.present) {
      map['normalized_medicine_name'] = Variable<String>(
        normalizedMedicineName.value,
      );
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (normalizedManufacturer.present) {
      map['normalized_manufacturer'] = Variable<String>(
        normalizedManufacturer.value,
      );
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (normalizedBatchNumber.present) {
      map['normalized_batch_number'] = Variable<String>(
        normalizedBatchNumber.value,
      );
    }
    if (mfgDate.present) {
      map['mfg_date'] = Variable<String>(mfgDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (alertType.present) {
      map['alert_type'] = Variable<String>(alertType.value);
    }
    if (recordStatus.present) {
      map['record_status'] = Variable<String>(recordStatus.value);
    }
    if (alertDate.present) {
      map['alert_date'] = Variable<String>(alertDate.value);
    }
    if (datasetMonth.present) {
      map['dataset_month'] = Variable<String>(datasetMonth.value);
    }
    if (sourceDocument.present) {
      map['source_document'] = Variable<String>(sourceDocument.value);
    }
    if (sourceDocumentUrl.present) {
      map['source_document_url'] = Variable<String>(sourceDocumentUrl.value);
    }
    if (sourceOrganisation.present) {
      map['source_organisation'] = Variable<String>(sourceOrganisation.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (additionalInfo.present) {
      map['additional_info'] = Variable<String>(additionalInfo.value);
    }
    if (allergyFlag.present) {
      map['allergy_flag'] = Variable<String>(allergyFlag.value);
    }
    if (datasetVersion.present) {
      map['dataset_version'] = Variable<String>(datasetVersion.value);
    }
    if (isSampleData.present) {
      map['is_sample_data'] = Variable<bool>(isSampleData.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicineAlertsCompanion(')
          ..write('id: $id, ')
          ..write('alertKey: $alertKey, ')
          ..write('medicineName: $medicineName, ')
          ..write('normalizedMedicineName: $normalizedMedicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('normalizedManufacturer: $normalizedManufacturer, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('normalizedBatchNumber: $normalizedBatchNumber, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('alertType: $alertType, ')
          ..write('recordStatus: $recordStatus, ')
          ..write('alertDate: $alertDate, ')
          ..write('datasetMonth: $datasetMonth, ')
          ..write('sourceDocument: $sourceDocument, ')
          ..write('sourceDocumentUrl: $sourceDocumentUrl, ')
          ..write('sourceOrganisation: $sourceOrganisation, ')
          ..write('state: $state, ')
          ..write('additionalInfo: $additionalInfo, ')
          ..write('allergyFlag: $allergyFlag, ')
          ..write('datasetVersion: $datasetVersion, ')
          ..write('isSampleData: $isSampleData, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AlertDatabaseUpdatesTable extends AlertDatabaseUpdates
    with TableInfo<$AlertDatabaseUpdatesTable, AlertDatabaseUpdate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertDatabaseUpdatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sourceLabelMeta = const VerificationMeta(
    'sourceLabel',
  );
  @override
  late final GeneratedColumn<String> sourceLabel = GeneratedColumn<String>(
    'source_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datasetMonthMeta = const VerificationMeta(
    'datasetMonth',
  );
  @override
  late final GeneratedColumn<String> datasetMonth = GeneratedColumn<String>(
    'dataset_month',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksumSha256Meta = const VerificationMeta(
    'checksumSha256',
  );
  @override
  late final GeneratedColumn<String> checksumSha256 = GeneratedColumn<String>(
    'checksum_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordCountMeta = const VerificationMeta(
    'recordCount',
  );
  @override
  late final GeneratedColumn<int> recordCount = GeneratedColumn<int>(
    'record_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duplicateCountMeta = const VerificationMeta(
    'duplicateCount',
  );
  @override
  late final GeneratedColumn<int> duplicateCount = GeneratedColumn<int>(
    'duplicate_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skippedCountMeta = const VerificationMeta(
    'skippedCount',
  );
  @override
  late final GeneratedColumn<int> skippedCount = GeneratedColumn<int>(
    'skipped_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('success'),
  );
  static const VerificationMeta _isOfficialMeta = const VerificationMeta(
    'isOfficial',
  );
  @override
  late final GeneratedColumn<bool> isOfficial = GeneratedColumn<bool>(
    'is_official',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_official" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    sourceLabel,
    sourceUrl,
    datasetMonth,
    checksumSha256,
    recordCount,
    duplicateCount,
    skippedCount,
    status,
    isOfficial,
    notes,
    importedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_database_updates';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertDatabaseUpdate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('source_label')) {
      context.handle(
        _sourceLabelMeta,
        sourceLabel.isAcceptableOrUnknown(
          data['source_label']!,
          _sourceLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceLabelMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('dataset_month')) {
      context.handle(
        _datasetMonthMeta,
        datasetMonth.isAcceptableOrUnknown(
          data['dataset_month']!,
          _datasetMonthMeta,
        ),
      );
    }
    if (data.containsKey('checksum_sha256')) {
      context.handle(
        _checksumSha256Meta,
        checksumSha256.isAcceptableOrUnknown(
          data['checksum_sha256']!,
          _checksumSha256Meta,
        ),
      );
    }
    if (data.containsKey('record_count')) {
      context.handle(
        _recordCountMeta,
        recordCount.isAcceptableOrUnknown(
          data['record_count']!,
          _recordCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordCountMeta);
    }
    if (data.containsKey('duplicate_count')) {
      context.handle(
        _duplicateCountMeta,
        duplicateCount.isAcceptableOrUnknown(
          data['duplicate_count']!,
          _duplicateCountMeta,
        ),
      );
    }
    if (data.containsKey('skipped_count')) {
      context.handle(
        _skippedCountMeta,
        skippedCount.isAcceptableOrUnknown(
          data['skipped_count']!,
          _skippedCountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_official')) {
      context.handle(
        _isOfficialMeta,
        isOfficial.isAcceptableOrUnknown(data['is_official']!, _isOfficialMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertDatabaseUpdate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertDatabaseUpdate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      sourceLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_label'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      datasetMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_month'],
      ),
      checksumSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum_sha256'],
      ),
      recordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_count'],
      )!,
      duplicateCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duplicate_count'],
      )!,
      skippedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      isOfficial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_official'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      )!,
    );
  }

  @override
  $AlertDatabaseUpdatesTable createAlias(String alias) {
    return $AlertDatabaseUpdatesTable(attachedDatabase, alias);
  }
}

class AlertDatabaseUpdate extends DataClass
    implements Insertable<AlertDatabaseUpdate> {
  final int id;
  final String version;
  final String sourceLabel;
  final String? sourceUrl;
  final String? datasetMonth;
  final String? checksumSha256;
  final int recordCount;
  final int duplicateCount;
  final int skippedCount;

  /// Status value: `success`, `failed`, or `rolled_back`.
  final String status;
  final bool isOfficial;
  final String? notes;
  final DateTime importedAt;
  const AlertDatabaseUpdate({
    required this.id,
    required this.version,
    required this.sourceLabel,
    this.sourceUrl,
    this.datasetMonth,
    this.checksumSha256,
    required this.recordCount,
    required this.duplicateCount,
    required this.skippedCount,
    required this.status,
    required this.isOfficial,
    this.notes,
    required this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version'] = Variable<String>(version);
    map['source_label'] = Variable<String>(sourceLabel);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || datasetMonth != null) {
      map['dataset_month'] = Variable<String>(datasetMonth);
    }
    if (!nullToAbsent || checksumSha256 != null) {
      map['checksum_sha256'] = Variable<String>(checksumSha256);
    }
    map['record_count'] = Variable<int>(recordCount);
    map['duplicate_count'] = Variable<int>(duplicateCount);
    map['skipped_count'] = Variable<int>(skippedCount);
    map['status'] = Variable<String>(status);
    map['is_official'] = Variable<bool>(isOfficial);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['imported_at'] = Variable<DateTime>(importedAt);
    return map;
  }

  AlertDatabaseUpdatesCompanion toCompanion(bool nullToAbsent) {
    return AlertDatabaseUpdatesCompanion(
      id: Value(id),
      version: Value(version),
      sourceLabel: Value(sourceLabel),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      datasetMonth: datasetMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(datasetMonth),
      checksumSha256: checksumSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(checksumSha256),
      recordCount: Value(recordCount),
      duplicateCount: Value(duplicateCount),
      skippedCount: Value(skippedCount),
      status: Value(status),
      isOfficial: Value(isOfficial),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      importedAt: Value(importedAt),
    );
  }

  factory AlertDatabaseUpdate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertDatabaseUpdate(
      id: serializer.fromJson<int>(json['id']),
      version: serializer.fromJson<String>(json['version']),
      sourceLabel: serializer.fromJson<String>(json['sourceLabel']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      datasetMonth: serializer.fromJson<String?>(json['datasetMonth']),
      checksumSha256: serializer.fromJson<String?>(json['checksumSha256']),
      recordCount: serializer.fromJson<int>(json['recordCount']),
      duplicateCount: serializer.fromJson<int>(json['duplicateCount']),
      skippedCount: serializer.fromJson<int>(json['skippedCount']),
      status: serializer.fromJson<String>(json['status']),
      isOfficial: serializer.fromJson<bool>(json['isOfficial']),
      notes: serializer.fromJson<String?>(json['notes']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'version': serializer.toJson<String>(version),
      'sourceLabel': serializer.toJson<String>(sourceLabel),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'datasetMonth': serializer.toJson<String?>(datasetMonth),
      'checksumSha256': serializer.toJson<String?>(checksumSha256),
      'recordCount': serializer.toJson<int>(recordCount),
      'duplicateCount': serializer.toJson<int>(duplicateCount),
      'skippedCount': serializer.toJson<int>(skippedCount),
      'status': serializer.toJson<String>(status),
      'isOfficial': serializer.toJson<bool>(isOfficial),
      'notes': serializer.toJson<String?>(notes),
      'importedAt': serializer.toJson<DateTime>(importedAt),
    };
  }

  AlertDatabaseUpdate copyWith({
    int? id,
    String? version,
    String? sourceLabel,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> datasetMonth = const Value.absent(),
    Value<String?> checksumSha256 = const Value.absent(),
    int? recordCount,
    int? duplicateCount,
    int? skippedCount,
    String? status,
    bool? isOfficial,
    Value<String?> notes = const Value.absent(),
    DateTime? importedAt,
  }) => AlertDatabaseUpdate(
    id: id ?? this.id,
    version: version ?? this.version,
    sourceLabel: sourceLabel ?? this.sourceLabel,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    datasetMonth: datasetMonth.present ? datasetMonth.value : this.datasetMonth,
    checksumSha256: checksumSha256.present
        ? checksumSha256.value
        : this.checksumSha256,
    recordCount: recordCount ?? this.recordCount,
    duplicateCount: duplicateCount ?? this.duplicateCount,
    skippedCount: skippedCount ?? this.skippedCount,
    status: status ?? this.status,
    isOfficial: isOfficial ?? this.isOfficial,
    notes: notes.present ? notes.value : this.notes,
    importedAt: importedAt ?? this.importedAt,
  );
  AlertDatabaseUpdate copyWithCompanion(AlertDatabaseUpdatesCompanion data) {
    return AlertDatabaseUpdate(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      sourceLabel: data.sourceLabel.present
          ? data.sourceLabel.value
          : this.sourceLabel,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      datasetMonth: data.datasetMonth.present
          ? data.datasetMonth.value
          : this.datasetMonth,
      checksumSha256: data.checksumSha256.present
          ? data.checksumSha256.value
          : this.checksumSha256,
      recordCount: data.recordCount.present
          ? data.recordCount.value
          : this.recordCount,
      duplicateCount: data.duplicateCount.present
          ? data.duplicateCount.value
          : this.duplicateCount,
      skippedCount: data.skippedCount.present
          ? data.skippedCount.value
          : this.skippedCount,
      status: data.status.present ? data.status.value : this.status,
      isOfficial: data.isOfficial.present
          ? data.isOfficial.value
          : this.isOfficial,
      notes: data.notes.present ? data.notes.value : this.notes,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertDatabaseUpdate(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('datasetMonth: $datasetMonth, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('recordCount: $recordCount, ')
          ..write('duplicateCount: $duplicateCount, ')
          ..write('skippedCount: $skippedCount, ')
          ..write('status: $status, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('notes: $notes, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    version,
    sourceLabel,
    sourceUrl,
    datasetMonth,
    checksumSha256,
    recordCount,
    duplicateCount,
    skippedCount,
    status,
    isOfficial,
    notes,
    importedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertDatabaseUpdate &&
          other.id == this.id &&
          other.version == this.version &&
          other.sourceLabel == this.sourceLabel &&
          other.sourceUrl == this.sourceUrl &&
          other.datasetMonth == this.datasetMonth &&
          other.checksumSha256 == this.checksumSha256 &&
          other.recordCount == this.recordCount &&
          other.duplicateCount == this.duplicateCount &&
          other.skippedCount == this.skippedCount &&
          other.status == this.status &&
          other.isOfficial == this.isOfficial &&
          other.notes == this.notes &&
          other.importedAt == this.importedAt);
}

class AlertDatabaseUpdatesCompanion
    extends UpdateCompanion<AlertDatabaseUpdate> {
  final Value<int> id;
  final Value<String> version;
  final Value<String> sourceLabel;
  final Value<String?> sourceUrl;
  final Value<String?> datasetMonth;
  final Value<String?> checksumSha256;
  final Value<int> recordCount;
  final Value<int> duplicateCount;
  final Value<int> skippedCount;
  final Value<String> status;
  final Value<bool> isOfficial;
  final Value<String?> notes;
  final Value<DateTime> importedAt;
  const AlertDatabaseUpdatesCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.sourceLabel = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.datasetMonth = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.duplicateCount = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.status = const Value.absent(),
    this.isOfficial = const Value.absent(),
    this.notes = const Value.absent(),
    this.importedAt = const Value.absent(),
  });
  AlertDatabaseUpdatesCompanion.insert({
    this.id = const Value.absent(),
    required String version,
    required String sourceLabel,
    this.sourceUrl = const Value.absent(),
    this.datasetMonth = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    required int recordCount,
    this.duplicateCount = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.status = const Value.absent(),
    this.isOfficial = const Value.absent(),
    this.notes = const Value.absent(),
    this.importedAt = const Value.absent(),
  }) : version = Value(version),
       sourceLabel = Value(sourceLabel),
       recordCount = Value(recordCount);
  static Insertable<AlertDatabaseUpdate> custom({
    Expression<int>? id,
    Expression<String>? version,
    Expression<String>? sourceLabel,
    Expression<String>? sourceUrl,
    Expression<String>? datasetMonth,
    Expression<String>? checksumSha256,
    Expression<int>? recordCount,
    Expression<int>? duplicateCount,
    Expression<int>? skippedCount,
    Expression<String>? status,
    Expression<bool>? isOfficial,
    Expression<String>? notes,
    Expression<DateTime>? importedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (sourceLabel != null) 'source_label': sourceLabel,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (datasetMonth != null) 'dataset_month': datasetMonth,
      if (checksumSha256 != null) 'checksum_sha256': checksumSha256,
      if (recordCount != null) 'record_count': recordCount,
      if (duplicateCount != null) 'duplicate_count': duplicateCount,
      if (skippedCount != null) 'skipped_count': skippedCount,
      if (status != null) 'status': status,
      if (isOfficial != null) 'is_official': isOfficial,
      if (notes != null) 'notes': notes,
      if (importedAt != null) 'imported_at': importedAt,
    });
  }

  AlertDatabaseUpdatesCompanion copyWith({
    Value<int>? id,
    Value<String>? version,
    Value<String>? sourceLabel,
    Value<String?>? sourceUrl,
    Value<String?>? datasetMonth,
    Value<String?>? checksumSha256,
    Value<int>? recordCount,
    Value<int>? duplicateCount,
    Value<int>? skippedCount,
    Value<String>? status,
    Value<bool>? isOfficial,
    Value<String?>? notes,
    Value<DateTime>? importedAt,
  }) {
    return AlertDatabaseUpdatesCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      datasetMonth: datasetMonth ?? this.datasetMonth,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      recordCount: recordCount ?? this.recordCount,
      duplicateCount: duplicateCount ?? this.duplicateCount,
      skippedCount: skippedCount ?? this.skippedCount,
      status: status ?? this.status,
      isOfficial: isOfficial ?? this.isOfficial,
      notes: notes ?? this.notes,
      importedAt: importedAt ?? this.importedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (sourceLabel.present) {
      map['source_label'] = Variable<String>(sourceLabel.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (datasetMonth.present) {
      map['dataset_month'] = Variable<String>(datasetMonth.value);
    }
    if (checksumSha256.present) {
      map['checksum_sha256'] = Variable<String>(checksumSha256.value);
    }
    if (recordCount.present) {
      map['record_count'] = Variable<int>(recordCount.value);
    }
    if (duplicateCount.present) {
      map['duplicate_count'] = Variable<int>(duplicateCount.value);
    }
    if (skippedCount.present) {
      map['skipped_count'] = Variable<int>(skippedCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isOfficial.present) {
      map['is_official'] = Variable<bool>(isOfficial.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertDatabaseUpdatesCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('datasetMonth: $datasetMonth, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('recordCount: $recordCount, ')
          ..write('duplicateCount: $duplicateCount, ')
          ..write('skippedCount: $skippedCount, ')
          ..write('status: $status, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('notes: $notes, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }
}

class $ExpiryNotificationLogsTable extends ExpiryNotificationLogs
    with TableInfo<$ExpiryNotificationLogsTable, ExpiryNotificationLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpiryNotificationLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<int> medicineId = GeneratedColumn<int>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderTypeMeta = const VerificationMeta(
    'reminderType',
  );
  @override
  late final GeneratedColumn<String> reminderType = GeneratedColumn<String>(
    'reminder_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledForMeta = const VerificationMeta(
    'scheduledFor',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledFor = GeneratedColumn<DateTime>(
    'scheduled_for',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeCodeMeta = const VerificationMeta(
    'localeCode',
  );
  @override
  late final GeneratedColumn<String> localeCode = GeneratedColumn<String>(
    'locale_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    notificationId,
    medicineId,
    reminderType,
    scheduledFor,
    title,
    body,
    localeCode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expiry_notification_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpiryNotificationLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('reminder_type')) {
      context.handle(
        _reminderTypeMeta,
        reminderType.isAcceptableOrUnknown(
          data['reminder_type']!,
          _reminderTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderTypeMeta);
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
        _scheduledForMeta,
        scheduledFor.isAcceptableOrUnknown(
          data['scheduled_for']!,
          _scheduledForMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledForMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('locale_code')) {
      context.handle(
        _localeCodeMeta,
        localeCode.isAcceptableOrUnknown(data['locale_code']!, _localeCodeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpiryNotificationLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpiryNotificationLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicine_id'],
      )!,
      reminderType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_type'],
      )!,
      scheduledFor: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_for'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      localeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale_code'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpiryNotificationLogsTable createAlias(String alias) {
    return $ExpiryNotificationLogsTable(attachedDatabase, alias);
  }
}

class ExpiryNotificationLog extends DataClass
    implements Insertable<ExpiryNotificationLog> {
  final int id;
  final int notificationId;
  final int medicineId;

  /// Reminder milestone: `30_days`, `7_days`, or `expiry_day`.
  final String reminderType;
  final DateTime scheduledFor;
  final String title;
  final String body;
  final String localeCode;
  final DateTime createdAt;
  const ExpiryNotificationLog({
    required this.id,
    required this.notificationId,
    required this.medicineId,
    required this.reminderType,
    required this.scheduledFor,
    required this.title,
    required this.body,
    required this.localeCode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['notification_id'] = Variable<int>(notificationId);
    map['medicine_id'] = Variable<int>(medicineId);
    map['reminder_type'] = Variable<String>(reminderType);
    map['scheduled_for'] = Variable<DateTime>(scheduledFor);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['locale_code'] = Variable<String>(localeCode);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpiryNotificationLogsCompanion toCompanion(bool nullToAbsent) {
    return ExpiryNotificationLogsCompanion(
      id: Value(id),
      notificationId: Value(notificationId),
      medicineId: Value(medicineId),
      reminderType: Value(reminderType),
      scheduledFor: Value(scheduledFor),
      title: Value(title),
      body: Value(body),
      localeCode: Value(localeCode),
      createdAt: Value(createdAt),
    );
  }

  factory ExpiryNotificationLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpiryNotificationLog(
      id: serializer.fromJson<int>(json['id']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
      medicineId: serializer.fromJson<int>(json['medicineId']),
      reminderType: serializer.fromJson<String>(json['reminderType']),
      scheduledFor: serializer.fromJson<DateTime>(json['scheduledFor']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      localeCode: serializer.fromJson<String>(json['localeCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'notificationId': serializer.toJson<int>(notificationId),
      'medicineId': serializer.toJson<int>(medicineId),
      'reminderType': serializer.toJson<String>(reminderType),
      'scheduledFor': serializer.toJson<DateTime>(scheduledFor),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'localeCode': serializer.toJson<String>(localeCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpiryNotificationLog copyWith({
    int? id,
    int? notificationId,
    int? medicineId,
    String? reminderType,
    DateTime? scheduledFor,
    String? title,
    String? body,
    String? localeCode,
    DateTime? createdAt,
  }) => ExpiryNotificationLog(
    id: id ?? this.id,
    notificationId: notificationId ?? this.notificationId,
    medicineId: medicineId ?? this.medicineId,
    reminderType: reminderType ?? this.reminderType,
    scheduledFor: scheduledFor ?? this.scheduledFor,
    title: title ?? this.title,
    body: body ?? this.body,
    localeCode: localeCode ?? this.localeCode,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpiryNotificationLog copyWithCompanion(
    ExpiryNotificationLogsCompanion data,
  ) {
    return ExpiryNotificationLog(
      id: data.id.present ? data.id.value : this.id,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      reminderType: data.reminderType.present
          ? data.reminderType.value
          : this.reminderType,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      localeCode: data.localeCode.present
          ? data.localeCode.value
          : this.localeCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpiryNotificationLog(')
          ..write('id: $id, ')
          ..write('notificationId: $notificationId, ')
          ..write('medicineId: $medicineId, ')
          ..write('reminderType: $reminderType, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('localeCode: $localeCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    notificationId,
    medicineId,
    reminderType,
    scheduledFor,
    title,
    body,
    localeCode,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpiryNotificationLog &&
          other.id == this.id &&
          other.notificationId == this.notificationId &&
          other.medicineId == this.medicineId &&
          other.reminderType == this.reminderType &&
          other.scheduledFor == this.scheduledFor &&
          other.title == this.title &&
          other.body == this.body &&
          other.localeCode == this.localeCode &&
          other.createdAt == this.createdAt);
}

class ExpiryNotificationLogsCompanion
    extends UpdateCompanion<ExpiryNotificationLog> {
  final Value<int> id;
  final Value<int> notificationId;
  final Value<int> medicineId;
  final Value<String> reminderType;
  final Value<DateTime> scheduledFor;
  final Value<String> title;
  final Value<String> body;
  final Value<String> localeCode;
  final Value<DateTime> createdAt;
  const ExpiryNotificationLogsCompanion({
    this.id = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.reminderType = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.localeCode = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpiryNotificationLogsCompanion.insert({
    this.id = const Value.absent(),
    required int notificationId,
    required int medicineId,
    required String reminderType,
    required DateTime scheduledFor,
    required String title,
    required String body,
    this.localeCode = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : notificationId = Value(notificationId),
       medicineId = Value(medicineId),
       reminderType = Value(reminderType),
       scheduledFor = Value(scheduledFor),
       title = Value(title),
       body = Value(body);
  static Insertable<ExpiryNotificationLog> custom({
    Expression<int>? id,
    Expression<int>? notificationId,
    Expression<int>? medicineId,
    Expression<String>? reminderType,
    Expression<DateTime>? scheduledFor,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? localeCode,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (notificationId != null) 'notification_id': notificationId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (reminderType != null) 'reminder_type': reminderType,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (localeCode != null) 'locale_code': localeCode,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpiryNotificationLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? notificationId,
    Value<int>? medicineId,
    Value<String>? reminderType,
    Value<DateTime>? scheduledFor,
    Value<String>? title,
    Value<String>? body,
    Value<String>? localeCode,
    Value<DateTime>? createdAt,
  }) {
    return ExpiryNotificationLogsCompanion(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      medicineId: medicineId ?? this.medicineId,
      reminderType: reminderType ?? this.reminderType,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      title: title ?? this.title,
      body: body ?? this.body,
      localeCode: localeCode ?? this.localeCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<int>(medicineId.value);
    }
    if (reminderType.present) {
      map['reminder_type'] = Variable<String>(reminderType.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<DateTime>(scheduledFor.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (localeCode.present) {
      map['locale_code'] = Variable<String>(localeCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpiryNotificationLogsCompanion(')
          ..write('id: $id, ')
          ..write('notificationId: $notificationId, ')
          ..write('medicineId: $medicineId, ')
          ..write('reminderType: $reminderType, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('localeCode: $localeCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $VerificationHistoryTable extends VerificationHistory
    with TableInfo<$VerificationHistoryTable, VerificationHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VerificationHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _medicineNameMeta = const VerificationMeta(
    'medicineName',
  );
  @override
  late final GeneratedColumn<String> medicineName = GeneratedColumn<String>(
    'medicine_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _batchNumberMeta = const VerificationMeta(
    'batchNumber',
  );
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mfgDateMeta = const VerificationMeta(
    'mfgDate',
  );
  @override
  late final GeneratedColumn<String> mfgDate = GeneratedColumn<String>(
    'mfg_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ocrRawTextMeta = const VerificationMeta(
    'ocrRawText',
  );
  @override
  late final GeneratedColumn<String> ocrRawText = GeneratedColumn<String>(
    'ocr_raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alertTypeMeta = const VerificationMeta(
    'alertType',
  );
  @override
  late final GeneratedColumn<String> alertType = GeneratedColumn<String>(
    'alert_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertDateMeta = const VerificationMeta(
    'alertDate',
  );
  @override
  late final GeneratedColumn<String> alertDate = GeneratedColumn<String>(
    'alert_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceDocumentMeta = const VerificationMeta(
    'sourceDocument',
  );
  @override
  late final GeneratedColumn<String> sourceDocument = GeneratedColumn<String>(
    'source_document',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceOrganisationMeta =
      const VerificationMeta('sourceOrganisation');
  @override
  late final GeneratedColumn<String> sourceOrganisation =
      GeneratedColumn<String>(
        'source_organisation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceDocumentUrlMeta = const VerificationMeta(
    'sourceDocumentUrl',
  );
  @override
  late final GeneratedColumn<String> sourceDocumentUrl =
      GeneratedColumn<String>(
        'source_document_url',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _alertDatasetVersionMeta =
      const VerificationMeta('alertDatasetVersion');
  @override
  late final GeneratedColumn<String> alertDatasetVersion =
      GeneratedColumn<String>(
        'alert_dataset_version',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _alertLastUpdatedAtMeta =
      const VerificationMeta('alertLastUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> alertLastUpdatedAt =
      GeneratedColumn<DateTime>(
        'alert_last_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isSampleAlertMeta = const VerificationMeta(
    'isSampleAlert',
  );
  @override
  late final GeneratedColumn<bool> isSampleAlert = GeneratedColumn<bool>(
    'is_sample_alert',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_sample_alert" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    medicineName,
    manufacturer,
    batchNumber,
    mfgDate,
    expiryDate,
    status,
    explanation,
    ocrRawText,
    alertType,
    alertDate,
    sourceDocument,
    sourceOrganisation,
    sourceDocumentUrl,
    alertDatasetVersion,
    alertLastUpdatedAt,
    isSampleAlert,
    verifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'verification_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<VerificationHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('medicine_name')) {
      context.handle(
        _medicineNameMeta,
        medicineName.isAcceptableOrUnknown(
          data['medicine_name']!,
          _medicineNameMeta,
        ),
      );
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    if (data.containsKey('batch_number')) {
      context.handle(
        _batchNumberMeta,
        batchNumber.isAcceptableOrUnknown(
          data['batch_number']!,
          _batchNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_batchNumberMeta);
    }
    if (data.containsKey('mfg_date')) {
      context.handle(
        _mfgDateMeta,
        mfgDate.isAcceptableOrUnknown(data['mfg_date']!, _mfgDateMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('ocr_raw_text')) {
      context.handle(
        _ocrRawTextMeta,
        ocrRawText.isAcceptableOrUnknown(
          data['ocr_raw_text']!,
          _ocrRawTextMeta,
        ),
      );
    }
    if (data.containsKey('alert_type')) {
      context.handle(
        _alertTypeMeta,
        alertType.isAcceptableOrUnknown(data['alert_type']!, _alertTypeMeta),
      );
    }
    if (data.containsKey('alert_date')) {
      context.handle(
        _alertDateMeta,
        alertDate.isAcceptableOrUnknown(data['alert_date']!, _alertDateMeta),
      );
    }
    if (data.containsKey('source_document')) {
      context.handle(
        _sourceDocumentMeta,
        sourceDocument.isAcceptableOrUnknown(
          data['source_document']!,
          _sourceDocumentMeta,
        ),
      );
    }
    if (data.containsKey('source_organisation')) {
      context.handle(
        _sourceOrganisationMeta,
        sourceOrganisation.isAcceptableOrUnknown(
          data['source_organisation']!,
          _sourceOrganisationMeta,
        ),
      );
    }
    if (data.containsKey('source_document_url')) {
      context.handle(
        _sourceDocumentUrlMeta,
        sourceDocumentUrl.isAcceptableOrUnknown(
          data['source_document_url']!,
          _sourceDocumentUrlMeta,
        ),
      );
    }
    if (data.containsKey('alert_dataset_version')) {
      context.handle(
        _alertDatasetVersionMeta,
        alertDatasetVersion.isAcceptableOrUnknown(
          data['alert_dataset_version']!,
          _alertDatasetVersionMeta,
        ),
      );
    }
    if (data.containsKey('alert_last_updated_at')) {
      context.handle(
        _alertLastUpdatedAtMeta,
        alertLastUpdatedAt.isAcceptableOrUnknown(
          data['alert_last_updated_at']!,
          _alertLastUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_sample_alert')) {
      context.handle(
        _isSampleAlertMeta,
        isSampleAlert.isAcceptableOrUnknown(
          data['is_sample_alert']!,
          _isSampleAlertMeta,
        ),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VerificationHistoryData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VerificationHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      medicineName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_name'],
      )!,
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      )!,
      batchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_number'],
      )!,
      mfgDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mfg_date'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      ocrRawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_raw_text'],
      )!,
      alertType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_type'],
      ),
      alertDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_date'],
      ),
      sourceDocument: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_document'],
      ),
      sourceOrganisation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_organisation'],
      ),
      sourceDocumentUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_document_url'],
      ),
      alertDatasetVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_dataset_version'],
      )!,
      alertLastUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}alert_last_updated_at'],
      ),
      isSampleAlert: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_sample_alert'],
      )!,
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      )!,
    );
  }

  @override
  $VerificationHistoryTable createAlias(String alias) {
    return $VerificationHistoryTable(attachedDatabase, alias);
  }
}

class VerificationHistoryData extends DataClass
    implements Insertable<VerificationHistoryData> {
  final int id;
  final String medicineName;
  final String manufacturer;
  final String batchNumber;
  final String? mfgDate;
  final String? expiryDate;

  /// Status label: `MATCH`, `NEAR MATCH`, or `NOT LISTED`.
  final String status;
  final String explanation;
  final String ocrRawText;
  final String? alertType;
  final String? alertDate;
  final String? sourceDocument;
  final String? sourceOrganisation;
  final String? sourceDocumentUrl;
  final String alertDatasetVersion;
  final DateTime? alertLastUpdatedAt;
  final bool isSampleAlert;
  final DateTime verifiedAt;
  const VerificationHistoryData({
    required this.id,
    required this.medicineName,
    required this.manufacturer,
    required this.batchNumber,
    this.mfgDate,
    this.expiryDate,
    required this.status,
    required this.explanation,
    required this.ocrRawText,
    this.alertType,
    this.alertDate,
    this.sourceDocument,
    this.sourceOrganisation,
    this.sourceDocumentUrl,
    required this.alertDatasetVersion,
    this.alertLastUpdatedAt,
    required this.isSampleAlert,
    required this.verifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['medicine_name'] = Variable<String>(medicineName);
    map['manufacturer'] = Variable<String>(manufacturer);
    map['batch_number'] = Variable<String>(batchNumber);
    if (!nullToAbsent || mfgDate != null) {
      map['mfg_date'] = Variable<String>(mfgDate);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    map['status'] = Variable<String>(status);
    map['explanation'] = Variable<String>(explanation);
    map['ocr_raw_text'] = Variable<String>(ocrRawText);
    if (!nullToAbsent || alertType != null) {
      map['alert_type'] = Variable<String>(alertType);
    }
    if (!nullToAbsent || alertDate != null) {
      map['alert_date'] = Variable<String>(alertDate);
    }
    if (!nullToAbsent || sourceDocument != null) {
      map['source_document'] = Variable<String>(sourceDocument);
    }
    if (!nullToAbsent || sourceOrganisation != null) {
      map['source_organisation'] = Variable<String>(sourceOrganisation);
    }
    if (!nullToAbsent || sourceDocumentUrl != null) {
      map['source_document_url'] = Variable<String>(sourceDocumentUrl);
    }
    map['alert_dataset_version'] = Variable<String>(alertDatasetVersion);
    if (!nullToAbsent || alertLastUpdatedAt != null) {
      map['alert_last_updated_at'] = Variable<DateTime>(alertLastUpdatedAt);
    }
    map['is_sample_alert'] = Variable<bool>(isSampleAlert);
    map['verified_at'] = Variable<DateTime>(verifiedAt);
    return map;
  }

  VerificationHistoryCompanion toCompanion(bool nullToAbsent) {
    return VerificationHistoryCompanion(
      id: Value(id),
      medicineName: Value(medicineName),
      manufacturer: Value(manufacturer),
      batchNumber: Value(batchNumber),
      mfgDate: mfgDate == null && nullToAbsent
          ? const Value.absent()
          : Value(mfgDate),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      status: Value(status),
      explanation: Value(explanation),
      ocrRawText: Value(ocrRawText),
      alertType: alertType == null && nullToAbsent
          ? const Value.absent()
          : Value(alertType),
      alertDate: alertDate == null && nullToAbsent
          ? const Value.absent()
          : Value(alertDate),
      sourceDocument: sourceDocument == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDocument),
      sourceOrganisation: sourceOrganisation == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceOrganisation),
      sourceDocumentUrl: sourceDocumentUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDocumentUrl),
      alertDatasetVersion: Value(alertDatasetVersion),
      alertLastUpdatedAt: alertLastUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(alertLastUpdatedAt),
      isSampleAlert: Value(isSampleAlert),
      verifiedAt: Value(verifiedAt),
    );
  }

  factory VerificationHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VerificationHistoryData(
      id: serializer.fromJson<int>(json['id']),
      medicineName: serializer.fromJson<String>(json['medicineName']),
      manufacturer: serializer.fromJson<String>(json['manufacturer']),
      batchNumber: serializer.fromJson<String>(json['batchNumber']),
      mfgDate: serializer.fromJson<String?>(json['mfgDate']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      status: serializer.fromJson<String>(json['status']),
      explanation: serializer.fromJson<String>(json['explanation']),
      ocrRawText: serializer.fromJson<String>(json['ocrRawText']),
      alertType: serializer.fromJson<String?>(json['alertType']),
      alertDate: serializer.fromJson<String?>(json['alertDate']),
      sourceDocument: serializer.fromJson<String?>(json['sourceDocument']),
      sourceOrganisation: serializer.fromJson<String?>(
        json['sourceOrganisation'],
      ),
      sourceDocumentUrl: serializer.fromJson<String?>(
        json['sourceDocumentUrl'],
      ),
      alertDatasetVersion: serializer.fromJson<String>(
        json['alertDatasetVersion'],
      ),
      alertLastUpdatedAt: serializer.fromJson<DateTime?>(
        json['alertLastUpdatedAt'],
      ),
      isSampleAlert: serializer.fromJson<bool>(json['isSampleAlert']),
      verifiedAt: serializer.fromJson<DateTime>(json['verifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'medicineName': serializer.toJson<String>(medicineName),
      'manufacturer': serializer.toJson<String>(manufacturer),
      'batchNumber': serializer.toJson<String>(batchNumber),
      'mfgDate': serializer.toJson<String?>(mfgDate),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'status': serializer.toJson<String>(status),
      'explanation': serializer.toJson<String>(explanation),
      'ocrRawText': serializer.toJson<String>(ocrRawText),
      'alertType': serializer.toJson<String?>(alertType),
      'alertDate': serializer.toJson<String?>(alertDate),
      'sourceDocument': serializer.toJson<String?>(sourceDocument),
      'sourceOrganisation': serializer.toJson<String?>(sourceOrganisation),
      'sourceDocumentUrl': serializer.toJson<String?>(sourceDocumentUrl),
      'alertDatasetVersion': serializer.toJson<String>(alertDatasetVersion),
      'alertLastUpdatedAt': serializer.toJson<DateTime?>(alertLastUpdatedAt),
      'isSampleAlert': serializer.toJson<bool>(isSampleAlert),
      'verifiedAt': serializer.toJson<DateTime>(verifiedAt),
    };
  }

  VerificationHistoryData copyWith({
    int? id,
    String? medicineName,
    String? manufacturer,
    String? batchNumber,
    Value<String?> mfgDate = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    String? status,
    String? explanation,
    String? ocrRawText,
    Value<String?> alertType = const Value.absent(),
    Value<String?> alertDate = const Value.absent(),
    Value<String?> sourceDocument = const Value.absent(),
    Value<String?> sourceOrganisation = const Value.absent(),
    Value<String?> sourceDocumentUrl = const Value.absent(),
    String? alertDatasetVersion,
    Value<DateTime?> alertLastUpdatedAt = const Value.absent(),
    bool? isSampleAlert,
    DateTime? verifiedAt,
  }) => VerificationHistoryData(
    id: id ?? this.id,
    medicineName: medicineName ?? this.medicineName,
    manufacturer: manufacturer ?? this.manufacturer,
    batchNumber: batchNumber ?? this.batchNumber,
    mfgDate: mfgDate.present ? mfgDate.value : this.mfgDate,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    status: status ?? this.status,
    explanation: explanation ?? this.explanation,
    ocrRawText: ocrRawText ?? this.ocrRawText,
    alertType: alertType.present ? alertType.value : this.alertType,
    alertDate: alertDate.present ? alertDate.value : this.alertDate,
    sourceDocument: sourceDocument.present
        ? sourceDocument.value
        : this.sourceDocument,
    sourceOrganisation: sourceOrganisation.present
        ? sourceOrganisation.value
        : this.sourceOrganisation,
    sourceDocumentUrl: sourceDocumentUrl.present
        ? sourceDocumentUrl.value
        : this.sourceDocumentUrl,
    alertDatasetVersion: alertDatasetVersion ?? this.alertDatasetVersion,
    alertLastUpdatedAt: alertLastUpdatedAt.present
        ? alertLastUpdatedAt.value
        : this.alertLastUpdatedAt,
    isSampleAlert: isSampleAlert ?? this.isSampleAlert,
    verifiedAt: verifiedAt ?? this.verifiedAt,
  );
  VerificationHistoryData copyWithCompanion(VerificationHistoryCompanion data) {
    return VerificationHistoryData(
      id: data.id.present ? data.id.value : this.id,
      medicineName: data.medicineName.present
          ? data.medicineName.value
          : this.medicineName,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      batchNumber: data.batchNumber.present
          ? data.batchNumber.value
          : this.batchNumber,
      mfgDate: data.mfgDate.present ? data.mfgDate.value : this.mfgDate,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      status: data.status.present ? data.status.value : this.status,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      ocrRawText: data.ocrRawText.present
          ? data.ocrRawText.value
          : this.ocrRawText,
      alertType: data.alertType.present ? data.alertType.value : this.alertType,
      alertDate: data.alertDate.present ? data.alertDate.value : this.alertDate,
      sourceDocument: data.sourceDocument.present
          ? data.sourceDocument.value
          : this.sourceDocument,
      sourceOrganisation: data.sourceOrganisation.present
          ? data.sourceOrganisation.value
          : this.sourceOrganisation,
      sourceDocumentUrl: data.sourceDocumentUrl.present
          ? data.sourceDocumentUrl.value
          : this.sourceDocumentUrl,
      alertDatasetVersion: data.alertDatasetVersion.present
          ? data.alertDatasetVersion.value
          : this.alertDatasetVersion,
      alertLastUpdatedAt: data.alertLastUpdatedAt.present
          ? data.alertLastUpdatedAt.value
          : this.alertLastUpdatedAt,
      isSampleAlert: data.isSampleAlert.present
          ? data.isSampleAlert.value
          : this.isSampleAlert,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VerificationHistoryData(')
          ..write('id: $id, ')
          ..write('medicineName: $medicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('explanation: $explanation, ')
          ..write('ocrRawText: $ocrRawText, ')
          ..write('alertType: $alertType, ')
          ..write('alertDate: $alertDate, ')
          ..write('sourceDocument: $sourceDocument, ')
          ..write('sourceOrganisation: $sourceOrganisation, ')
          ..write('sourceDocumentUrl: $sourceDocumentUrl, ')
          ..write('alertDatasetVersion: $alertDatasetVersion, ')
          ..write('alertLastUpdatedAt: $alertLastUpdatedAt, ')
          ..write('isSampleAlert: $isSampleAlert, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    medicineName,
    manufacturer,
    batchNumber,
    mfgDate,
    expiryDate,
    status,
    explanation,
    ocrRawText,
    alertType,
    alertDate,
    sourceDocument,
    sourceOrganisation,
    sourceDocumentUrl,
    alertDatasetVersion,
    alertLastUpdatedAt,
    isSampleAlert,
    verifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VerificationHistoryData &&
          other.id == this.id &&
          other.medicineName == this.medicineName &&
          other.manufacturer == this.manufacturer &&
          other.batchNumber == this.batchNumber &&
          other.mfgDate == this.mfgDate &&
          other.expiryDate == this.expiryDate &&
          other.status == this.status &&
          other.explanation == this.explanation &&
          other.ocrRawText == this.ocrRawText &&
          other.alertType == this.alertType &&
          other.alertDate == this.alertDate &&
          other.sourceDocument == this.sourceDocument &&
          other.sourceOrganisation == this.sourceOrganisation &&
          other.sourceDocumentUrl == this.sourceDocumentUrl &&
          other.alertDatasetVersion == this.alertDatasetVersion &&
          other.alertLastUpdatedAt == this.alertLastUpdatedAt &&
          other.isSampleAlert == this.isSampleAlert &&
          other.verifiedAt == this.verifiedAt);
}

class VerificationHistoryCompanion
    extends UpdateCompanion<VerificationHistoryData> {
  final Value<int> id;
  final Value<String> medicineName;
  final Value<String> manufacturer;
  final Value<String> batchNumber;
  final Value<String?> mfgDate;
  final Value<String?> expiryDate;
  final Value<String> status;
  final Value<String> explanation;
  final Value<String> ocrRawText;
  final Value<String?> alertType;
  final Value<String?> alertDate;
  final Value<String?> sourceDocument;
  final Value<String?> sourceOrganisation;
  final Value<String?> sourceDocumentUrl;
  final Value<String> alertDatasetVersion;
  final Value<DateTime?> alertLastUpdatedAt;
  final Value<bool> isSampleAlert;
  final Value<DateTime> verifiedAt;
  const VerificationHistoryCompanion({
    this.id = const Value.absent(),
    this.medicineName = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.status = const Value.absent(),
    this.explanation = const Value.absent(),
    this.ocrRawText = const Value.absent(),
    this.alertType = const Value.absent(),
    this.alertDate = const Value.absent(),
    this.sourceDocument = const Value.absent(),
    this.sourceOrganisation = const Value.absent(),
    this.sourceDocumentUrl = const Value.absent(),
    this.alertDatasetVersion = const Value.absent(),
    this.alertLastUpdatedAt = const Value.absent(),
    this.isSampleAlert = const Value.absent(),
    this.verifiedAt = const Value.absent(),
  });
  VerificationHistoryCompanion.insert({
    this.id = const Value.absent(),
    this.medicineName = const Value.absent(),
    this.manufacturer = const Value.absent(),
    required String batchNumber,
    this.mfgDate = const Value.absent(),
    this.expiryDate = const Value.absent(),
    required String status,
    required String explanation,
    this.ocrRawText = const Value.absent(),
    this.alertType = const Value.absent(),
    this.alertDate = const Value.absent(),
    this.sourceDocument = const Value.absent(),
    this.sourceOrganisation = const Value.absent(),
    this.sourceDocumentUrl = const Value.absent(),
    this.alertDatasetVersion = const Value.absent(),
    this.alertLastUpdatedAt = const Value.absent(),
    this.isSampleAlert = const Value.absent(),
    this.verifiedAt = const Value.absent(),
  }) : batchNumber = Value(batchNumber),
       status = Value(status),
       explanation = Value(explanation);
  static Insertable<VerificationHistoryData> custom({
    Expression<int>? id,
    Expression<String>? medicineName,
    Expression<String>? manufacturer,
    Expression<String>? batchNumber,
    Expression<String>? mfgDate,
    Expression<String>? expiryDate,
    Expression<String>? status,
    Expression<String>? explanation,
    Expression<String>? ocrRawText,
    Expression<String>? alertType,
    Expression<String>? alertDate,
    Expression<String>? sourceDocument,
    Expression<String>? sourceOrganisation,
    Expression<String>? sourceDocumentUrl,
    Expression<String>? alertDatasetVersion,
    Expression<DateTime>? alertLastUpdatedAt,
    Expression<bool>? isSampleAlert,
    Expression<DateTime>? verifiedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicineName != null) 'medicine_name': medicineName,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (mfgDate != null) 'mfg_date': mfgDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (status != null) 'status': status,
      if (explanation != null) 'explanation': explanation,
      if (ocrRawText != null) 'ocr_raw_text': ocrRawText,
      if (alertType != null) 'alert_type': alertType,
      if (alertDate != null) 'alert_date': alertDate,
      if (sourceDocument != null) 'source_document': sourceDocument,
      if (sourceOrganisation != null) 'source_organisation': sourceOrganisation,
      if (sourceDocumentUrl != null) 'source_document_url': sourceDocumentUrl,
      if (alertDatasetVersion != null)
        'alert_dataset_version': alertDatasetVersion,
      if (alertLastUpdatedAt != null)
        'alert_last_updated_at': alertLastUpdatedAt,
      if (isSampleAlert != null) 'is_sample_alert': isSampleAlert,
      if (verifiedAt != null) 'verified_at': verifiedAt,
    });
  }

  VerificationHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? medicineName,
    Value<String>? manufacturer,
    Value<String>? batchNumber,
    Value<String?>? mfgDate,
    Value<String?>? expiryDate,
    Value<String>? status,
    Value<String>? explanation,
    Value<String>? ocrRawText,
    Value<String?>? alertType,
    Value<String?>? alertDate,
    Value<String?>? sourceDocument,
    Value<String?>? sourceOrganisation,
    Value<String?>? sourceDocumentUrl,
    Value<String>? alertDatasetVersion,
    Value<DateTime?>? alertLastUpdatedAt,
    Value<bool>? isSampleAlert,
    Value<DateTime>? verifiedAt,
  }) {
    return VerificationHistoryCompanion(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      manufacturer: manufacturer ?? this.manufacturer,
      batchNumber: batchNumber ?? this.batchNumber,
      mfgDate: mfgDate ?? this.mfgDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      explanation: explanation ?? this.explanation,
      ocrRawText: ocrRawText ?? this.ocrRawText,
      alertType: alertType ?? this.alertType,
      alertDate: alertDate ?? this.alertDate,
      sourceDocument: sourceDocument ?? this.sourceDocument,
      sourceOrganisation: sourceOrganisation ?? this.sourceOrganisation,
      sourceDocumentUrl: sourceDocumentUrl ?? this.sourceDocumentUrl,
      alertDatasetVersion: alertDatasetVersion ?? this.alertDatasetVersion,
      alertLastUpdatedAt: alertLastUpdatedAt ?? this.alertLastUpdatedAt,
      isSampleAlert: isSampleAlert ?? this.isSampleAlert,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (medicineName.present) {
      map['medicine_name'] = Variable<String>(medicineName.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (mfgDate.present) {
      map['mfg_date'] = Variable<String>(mfgDate.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (ocrRawText.present) {
      map['ocr_raw_text'] = Variable<String>(ocrRawText.value);
    }
    if (alertType.present) {
      map['alert_type'] = Variable<String>(alertType.value);
    }
    if (alertDate.present) {
      map['alert_date'] = Variable<String>(alertDate.value);
    }
    if (sourceDocument.present) {
      map['source_document'] = Variable<String>(sourceDocument.value);
    }
    if (sourceOrganisation.present) {
      map['source_organisation'] = Variable<String>(sourceOrganisation.value);
    }
    if (sourceDocumentUrl.present) {
      map['source_document_url'] = Variable<String>(sourceDocumentUrl.value);
    }
    if (alertDatasetVersion.present) {
      map['alert_dataset_version'] = Variable<String>(
        alertDatasetVersion.value,
      );
    }
    if (alertLastUpdatedAt.present) {
      map['alert_last_updated_at'] = Variable<DateTime>(
        alertLastUpdatedAt.value,
      );
    }
    if (isSampleAlert.present) {
      map['is_sample_alert'] = Variable<bool>(isSampleAlert.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VerificationHistoryCompanion(')
          ..write('id: $id, ')
          ..write('medicineName: $medicineName, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('mfgDate: $mfgDate, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('status: $status, ')
          ..write('explanation: $explanation, ')
          ..write('ocrRawText: $ocrRawText, ')
          ..write('alertType: $alertType, ')
          ..write('alertDate: $alertDate, ')
          ..write('sourceDocument: $sourceDocument, ')
          ..write('sourceOrganisation: $sourceOrganisation, ')
          ..write('sourceDocumentUrl: $sourceDocumentUrl, ')
          ..write('alertDatasetVersion: $alertDatasetVersion, ')
          ..write('alertLastUpdatedAt: $alertLastUpdatedAt, ')
          ..write('isSampleAlert: $isSampleAlert, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $SuppliersTable suppliers = $SuppliersTable(this);
  late final $MedicineAlertsTable medicineAlerts = $MedicineAlertsTable(this);
  late final $AlertDatabaseUpdatesTable alertDatabaseUpdates =
      $AlertDatabaseUpdatesTable(this);
  late final $ExpiryNotificationLogsTable expiryNotificationLogs =
      $ExpiryNotificationLogsTable(this);
  late final $VerificationHistoryTable verificationHistory =
      $VerificationHistoryTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    purchases,
    suppliers,
    medicineAlerts,
    alertDatabaseUpdates,
    expiryNotificationLogs,
    verificationHistory,
  ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  required String fullName,
  required String phone,
  required String email,
  required String passwordHash,
  required String role,
  Value<DateTime> createdAt,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<int> id,
  Value<String> fullName,
  Value<String> phone,
  Value<String> email,
  Value<String> passwordHash,
  Value<String> role,
  Value<DateTime> createdAt,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                fullName: fullName,
                phone: phone,
                email: email,
                passwordHash: passwordHash,
                role: role,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fullName,
                required String phone,
                required String email,
                required String passwordHash,
                required String role,
                Value<DateTime> createdAt = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                fullName: fullName,
                phone: phone,
                email: email,
                passwordHash: passwordHash,
                role: role,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  BaseReferences<_$AppDatabase, $UsersTable, User>(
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

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder = PurchasesCompanion Function({
  Value<int> id,
  required String batchNumber,
  required String medicineName,
  Value<String> manufacturer,
  Value<int?> supplierId,
  Value<String> supplier,
  Value<int> quantity,
  Value<DateTime?> supplyDate,
  Value<DateTime?> mfgDate,
  Value<DateTime?> expiryDate,
  required String alertStatus,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$PurchasesTableUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<int> id,
  Value<String> batchNumber,
  Value<String> medicineName,
  Value<String> manufacturer,
  Value<int?> supplierId,
  Value<String> supplier,
  Value<int> quantity,
  Value<DateTime?> supplyDate,
  Value<DateTime?> mfgDate,
  Value<DateTime?> expiryDate,
  Value<String> alertStatus,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

class $$PurchasesTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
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

  ColumnFilters<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertStatus => $composableBuilder(
    column: $table.alertStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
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

  ColumnOrderings<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertStatus => $composableBuilder(
    column: $table.alertStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get mfgDate =>
      $composableBuilder(column: $table.mfgDate, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertStatus => $composableBuilder(
    column: $table.alertStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasesTable,
          Purchase,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
          Purchase,
          PrefetchHooks Function()
        > {
  $$PurchasesTableTableManager(_$AppDatabase db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> batchNumber = const Value.absent(),
                Value<String> medicineName = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<int?> supplierId = const Value.absent(),
                Value<String> supplier = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime?> supplyDate = const Value.absent(),
                Value<DateTime?> mfgDate = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<String> alertStatus = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                batchNumber: batchNumber,
                medicineName: medicineName,
                manufacturer: manufacturer,
                supplierId: supplierId,
                supplier: supplier,
                quantity: quantity,
                supplyDate: supplyDate,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                alertStatus: alertStatus,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String batchNumber,
                required String medicineName,
                Value<String> manufacturer = const Value.absent(),
                Value<int?> supplierId = const Value.absent(),
                Value<String> supplier = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime?> supplyDate = const Value.absent(),
                Value<DateTime?> mfgDate = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                required String alertStatus,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                batchNumber: batchNumber,
                medicineName: medicineName,
                manufacturer: manufacturer,
                supplierId: supplierId,
                supplier: supplier,
                quantity: quantity,
                supplyDate: supplyDate,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                alertStatus: alertStatus,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTable, Purchase>(table),
                  BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>(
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

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasesTable,
      Purchase,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
      Purchase,
      PrefetchHooks Function()
    >;
typedef $$SuppliersTableCreateCompanionBuilder = SuppliersCompanion Function({
  Value<int> id,
  required String name,
  Value<String> phone,
  Value<String> address,
  Value<String> referenceId,
  Value<DateTime> createdAt,
});
typedef $$SuppliersTableUpdateCompanionBuilder = SuppliersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> phone,
  Value<String> address,
  Value<String> referenceId,
  Value<DateTime> createdAt,
});

class $$SuppliersTableFilterComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableFilterComposer({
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

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuppliersTableOrderingComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableOrderingComposer({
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

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuppliersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableAnnotationComposer({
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

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SuppliersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuppliersTable,
          Supplier,
          $$SuppliersTableFilterComposer,
          $$SuppliersTableOrderingComposer,
          $$SuppliersTableAnnotationComposer,
          $$SuppliersTableCreateCompanionBuilder,
          $$SuppliersTableUpdateCompanionBuilder,
          (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
          Supplier,
          PrefetchHooks Function()
        > {
  $$SuppliersTableTableManager(_$AppDatabase db, $SuppliersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuppliersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuppliersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuppliersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> referenceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SuppliersCompanion(
                id: id,
                name: name,
                phone: phone,
                address: address,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> phone = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> referenceId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SuppliersCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                address: address,
                referenceId: referenceId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuppliersTable, Supplier>(table),
                  BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>(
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

typedef $$SuppliersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuppliersTable,
      Supplier,
      $$SuppliersTableFilterComposer,
      $$SuppliersTableOrderingComposer,
      $$SuppliersTableAnnotationComposer,
      $$SuppliersTableCreateCompanionBuilder,
      $$SuppliersTableUpdateCompanionBuilder,
      (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
      Supplier,
      PrefetchHooks Function()
    >;
typedef $$MedicineAlertsTableCreateCompanionBuilder =
    MedicineAlertsCompanion Function({
      Value<int> id,
      required String alertKey,
      required String medicineName,
      Value<String> normalizedMedicineName,
      Value<String> manufacturer,
      Value<String> normalizedManufacturer,
      required String batchNumber,
      Value<String> normalizedBatchNumber,
      Value<String?> mfgDate,
      Value<String?> expiryDate,
      required String alertType,
      Value<String> recordStatus,
      required String alertDate,
      Value<String> datasetMonth,
      required String sourceDocument,
      Value<String?> sourceDocumentUrl,
      Value<String> sourceOrganisation,
      Value<String?> state,
      Value<String?> additionalInfo,
      Value<String> allergyFlag,
      required String datasetVersion,
      Value<bool> isSampleData,
      Value<DateTime> updatedAt,
    });
typedef $$MedicineAlertsTableUpdateCompanionBuilder =
    MedicineAlertsCompanion Function({
      Value<int> id,
      Value<String> alertKey,
      Value<String> medicineName,
      Value<String> normalizedMedicineName,
      Value<String> manufacturer,
      Value<String> normalizedManufacturer,
      Value<String> batchNumber,
      Value<String> normalizedBatchNumber,
      Value<String?> mfgDate,
      Value<String?> expiryDate,
      Value<String> alertType,
      Value<String> recordStatus,
      Value<String> alertDate,
      Value<String> datasetMonth,
      Value<String> sourceDocument,
      Value<String?> sourceDocumentUrl,
      Value<String> sourceOrganisation,
      Value<String?> state,
      Value<String?> additionalInfo,
      Value<String> allergyFlag,
      Value<String> datasetVersion,
      Value<bool> isSampleData,
      Value<DateTime> updatedAt,
    });

class $$MedicineAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicineAlertsTable> {
  $$MedicineAlertsTableFilterComposer({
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

  ColumnFilters<String> get alertKey => $composableBuilder(
    column: $table.alertKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedMedicineName => $composableBuilder(
    column: $table.normalizedMedicineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedManufacturer => $composableBuilder(
    column: $table.normalizedManufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedBatchNumber => $composableBuilder(
    column: $table.normalizedBatchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertDate => $composableBuilder(
    column: $table.alertDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergyFlag => $composableBuilder(
    column: $table.allergyFlag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSampleData => $composableBuilder(
    column: $table.isSampleData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicineAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicineAlertsTable> {
  $$MedicineAlertsTableOrderingComposer({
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

  ColumnOrderings<String> get alertKey => $composableBuilder(
    column: $table.alertKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedMedicineName => $composableBuilder(
    column: $table.normalizedMedicineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedManufacturer => $composableBuilder(
    column: $table.normalizedManufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedBatchNumber => $composableBuilder(
    column: $table.normalizedBatchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertDate => $composableBuilder(
    column: $table.alertDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergyFlag => $composableBuilder(
    column: $table.allergyFlag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSampleData => $composableBuilder(
    column: $table.isSampleData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicineAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicineAlertsTable> {
  $$MedicineAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get alertKey =>
      $composableBuilder(column: $table.alertKey, builder: (column) => column);

  GeneratedColumn<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedMedicineName => $composableBuilder(
    column: $table.normalizedMedicineName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedManufacturer => $composableBuilder(
    column: $table.normalizedManufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedBatchNumber => $composableBuilder(
    column: $table.normalizedBatchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mfgDate =>
      $composableBuilder(column: $table.mfgDate, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertType =>
      $composableBuilder(column: $table.alertType, builder: (column) => column);

  GeneratedColumn<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertDate =>
      $composableBuilder(column: $table.alertDate, builder: (column) => column);

  GeneratedColumn<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get additionalInfo => $composableBuilder(
    column: $table.additionalInfo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allergyFlag => $composableBuilder(
    column: $table.allergyFlag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datasetVersion => $composableBuilder(
    column: $table.datasetVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSampleData => $composableBuilder(
    column: $table.isSampleData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MedicineAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicineAlertsTable,
          MedicineAlert,
          $$MedicineAlertsTableFilterComposer,
          $$MedicineAlertsTableOrderingComposer,
          $$MedicineAlertsTableAnnotationComposer,
          $$MedicineAlertsTableCreateCompanionBuilder,
          $$MedicineAlertsTableUpdateCompanionBuilder,
          (
            MedicineAlert,
            BaseReferences<_$AppDatabase, $MedicineAlertsTable, MedicineAlert>,
          ),
          MedicineAlert,
          PrefetchHooks Function()
        > {
  $$MedicineAlertsTableTableManager(
    _$AppDatabase db,
    $MedicineAlertsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicineAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicineAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicineAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> alertKey = const Value.absent(),
                Value<String> medicineName = const Value.absent(),
                Value<String> normalizedMedicineName = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<String> normalizedManufacturer = const Value.absent(),
                Value<String> batchNumber = const Value.absent(),
                Value<String> normalizedBatchNumber = const Value.absent(),
                Value<String?> mfgDate = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> alertType = const Value.absent(),
                Value<String> recordStatus = const Value.absent(),
                Value<String> alertDate = const Value.absent(),
                Value<String> datasetMonth = const Value.absent(),
                Value<String> sourceDocument = const Value.absent(),
                Value<String?> sourceDocumentUrl = const Value.absent(),
                Value<String> sourceOrganisation = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> additionalInfo = const Value.absent(),
                Value<String> allergyFlag = const Value.absent(),
                Value<String> datasetVersion = const Value.absent(),
                Value<bool> isSampleData = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MedicineAlertsCompanion(
                id: id,
                alertKey: alertKey,
                medicineName: medicineName,
                normalizedMedicineName: normalizedMedicineName,
                manufacturer: manufacturer,
                normalizedManufacturer: normalizedManufacturer,
                batchNumber: batchNumber,
                normalizedBatchNumber: normalizedBatchNumber,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                alertType: alertType,
                recordStatus: recordStatus,
                alertDate: alertDate,
                datasetMonth: datasetMonth,
                sourceDocument: sourceDocument,
                sourceDocumentUrl: sourceDocumentUrl,
                sourceOrganisation: sourceOrganisation,
                state: state,
                additionalInfo: additionalInfo,
                allergyFlag: allergyFlag,
                datasetVersion: datasetVersion,
                isSampleData: isSampleData,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String alertKey,
                required String medicineName,
                Value<String> normalizedMedicineName = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<String> normalizedManufacturer = const Value.absent(),
                required String batchNumber,
                Value<String> normalizedBatchNumber = const Value.absent(),
                Value<String?> mfgDate = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                required String alertType,
                Value<String> recordStatus = const Value.absent(),
                required String alertDate,
                Value<String> datasetMonth = const Value.absent(),
                required String sourceDocument,
                Value<String?> sourceDocumentUrl = const Value.absent(),
                Value<String> sourceOrganisation = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> additionalInfo = const Value.absent(),
                Value<String> allergyFlag = const Value.absent(),
                required String datasetVersion,
                Value<bool> isSampleData = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MedicineAlertsCompanion.insert(
                id: id,
                alertKey: alertKey,
                medicineName: medicineName,
                normalizedMedicineName: normalizedMedicineName,
                manufacturer: manufacturer,
                normalizedManufacturer: normalizedManufacturer,
                batchNumber: batchNumber,
                normalizedBatchNumber: normalizedBatchNumber,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                alertType: alertType,
                recordStatus: recordStatus,
                alertDate: alertDate,
                datasetMonth: datasetMonth,
                sourceDocument: sourceDocument,
                sourceDocumentUrl: sourceDocumentUrl,
                sourceOrganisation: sourceOrganisation,
                state: state,
                additionalInfo: additionalInfo,
                allergyFlag: allergyFlag,
                datasetVersion: datasetVersion,
                isSampleData: isSampleData,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicineAlertsTable, MedicineAlert>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MedicineAlertsTable,
                    MedicineAlert
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicineAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicineAlertsTable,
      MedicineAlert,
      $$MedicineAlertsTableFilterComposer,
      $$MedicineAlertsTableOrderingComposer,
      $$MedicineAlertsTableAnnotationComposer,
      $$MedicineAlertsTableCreateCompanionBuilder,
      $$MedicineAlertsTableUpdateCompanionBuilder,
      (
        MedicineAlert,
        BaseReferences<_$AppDatabase, $MedicineAlertsTable, MedicineAlert>,
      ),
      MedicineAlert,
      PrefetchHooks Function()
    >;
typedef $$AlertDatabaseUpdatesTableCreateCompanionBuilder =
    AlertDatabaseUpdatesCompanion Function({
      Value<int> id,
      required String version,
      required String sourceLabel,
      Value<String?> sourceUrl,
      Value<String?> datasetMonth,
      Value<String?> checksumSha256,
      required int recordCount,
      Value<int> duplicateCount,
      Value<int> skippedCount,
      Value<String> status,
      Value<bool> isOfficial,
      Value<String?> notes,
      Value<DateTime> importedAt,
    });
typedef $$AlertDatabaseUpdatesTableUpdateCompanionBuilder =
    AlertDatabaseUpdatesCompanion Function({
      Value<int> id,
      Value<String> version,
      Value<String> sourceLabel,
      Value<String?> sourceUrl,
      Value<String?> datasetMonth,
      Value<String?> checksumSha256,
      Value<int> recordCount,
      Value<int> duplicateCount,
      Value<int> skippedCount,
      Value<String> status,
      Value<bool> isOfficial,
      Value<String?> notes,
      Value<DateTime> importedAt,
    });

class $$AlertDatabaseUpdatesTableFilterComposer
    extends Composer<_$AppDatabase, $AlertDatabaseUpdatesTable> {
  $$AlertDatabaseUpdatesTableFilterComposer({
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

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duplicateCount => $composableBuilder(
    column: $table.duplicateCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOfficial => $composableBuilder(
    column: $table.isOfficial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertDatabaseUpdatesTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertDatabaseUpdatesTable> {
  $$AlertDatabaseUpdatesTableOrderingComposer({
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

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duplicateCount => $composableBuilder(
    column: $table.duplicateCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOfficial => $composableBuilder(
    column: $table.isOfficial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertDatabaseUpdatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertDatabaseUpdatesTable> {
  $$AlertDatabaseUpdatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get datasetMonth => $composableBuilder(
    column: $table.datasetMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duplicateCount => $composableBuilder(
    column: $table.duplicateCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isOfficial => $composableBuilder(
    column: $table.isOfficial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$AlertDatabaseUpdatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertDatabaseUpdatesTable,
          AlertDatabaseUpdate,
          $$AlertDatabaseUpdatesTableFilterComposer,
          $$AlertDatabaseUpdatesTableOrderingComposer,
          $$AlertDatabaseUpdatesTableAnnotationComposer,
          $$AlertDatabaseUpdatesTableCreateCompanionBuilder,
          $$AlertDatabaseUpdatesTableUpdateCompanionBuilder,
          (
            AlertDatabaseUpdate,
            BaseReferences<
              _$AppDatabase,
              $AlertDatabaseUpdatesTable,
              AlertDatabaseUpdate
            >,
          ),
          AlertDatabaseUpdate,
          PrefetchHooks Function()
        > {
  $$AlertDatabaseUpdatesTableTableManager(
    _$AppDatabase db,
    $AlertDatabaseUpdatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertDatabaseUpdatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertDatabaseUpdatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AlertDatabaseUpdatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> sourceLabel = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> datasetMonth = const Value.absent(),
                Value<String?> checksumSha256 = const Value.absent(),
                Value<int> recordCount = const Value.absent(),
                Value<int> duplicateCount = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isOfficial = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
              }) => AlertDatabaseUpdatesCompanion(
                id: id,
                version: version,
                sourceLabel: sourceLabel,
                sourceUrl: sourceUrl,
                datasetMonth: datasetMonth,
                checksumSha256: checksumSha256,
                recordCount: recordCount,
                duplicateCount: duplicateCount,
                skippedCount: skippedCount,
                status: status,
                isOfficial: isOfficial,
                notes: notes,
                importedAt: importedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String version,
                required String sourceLabel,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> datasetMonth = const Value.absent(),
                Value<String?> checksumSha256 = const Value.absent(),
                required int recordCount,
                Value<int> duplicateCount = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> isOfficial = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
              }) => AlertDatabaseUpdatesCompanion.insert(
                id: id,
                version: version,
                sourceLabel: sourceLabel,
                sourceUrl: sourceUrl,
                datasetMonth: datasetMonth,
                checksumSha256: checksumSha256,
                recordCount: recordCount,
                duplicateCount: duplicateCount,
                skippedCount: skippedCount,
                status: status,
                isOfficial: isOfficial,
                notes: notes,
                importedAt: importedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertDatabaseUpdatesTable, AlertDatabaseUpdate>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AlertDatabaseUpdatesTable,
                    AlertDatabaseUpdate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlertDatabaseUpdatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertDatabaseUpdatesTable,
      AlertDatabaseUpdate,
      $$AlertDatabaseUpdatesTableFilterComposer,
      $$AlertDatabaseUpdatesTableOrderingComposer,
      $$AlertDatabaseUpdatesTableAnnotationComposer,
      $$AlertDatabaseUpdatesTableCreateCompanionBuilder,
      $$AlertDatabaseUpdatesTableUpdateCompanionBuilder,
      (
        AlertDatabaseUpdate,
        BaseReferences<
          _$AppDatabase,
          $AlertDatabaseUpdatesTable,
          AlertDatabaseUpdate
        >,
      ),
      AlertDatabaseUpdate,
      PrefetchHooks Function()
    >;
typedef $$ExpiryNotificationLogsTableCreateCompanionBuilder =
    ExpiryNotificationLogsCompanion Function({
      Value<int> id,
      required int notificationId,
      required int medicineId,
      required String reminderType,
      required DateTime scheduledFor,
      required String title,
      required String body,
      Value<String> localeCode,
      Value<DateTime> createdAt,
    });
typedef $$ExpiryNotificationLogsTableUpdateCompanionBuilder =
    ExpiryNotificationLogsCompanion Function({
      Value<int> id,
      Value<int> notificationId,
      Value<int> medicineId,
      Value<String> reminderType,
      Value<DateTime> scheduledFor,
      Value<String> title,
      Value<String> body,
      Value<String> localeCode,
      Value<DateTime> createdAt,
    });

class $$ExpiryNotificationLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpiryNotificationLogsTable> {
  $$ExpiryNotificationLogsTableFilterComposer({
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

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpiryNotificationLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpiryNotificationLogsTable> {
  $$ExpiryNotificationLogsTableOrderingComposer({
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

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpiryNotificationLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpiryNotificationLogsTable> {
  $$ExpiryNotificationLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get localeCode => $composableBuilder(
    column: $table.localeCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpiryNotificationLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpiryNotificationLogsTable,
          ExpiryNotificationLog,
          $$ExpiryNotificationLogsTableFilterComposer,
          $$ExpiryNotificationLogsTableOrderingComposer,
          $$ExpiryNotificationLogsTableAnnotationComposer,
          $$ExpiryNotificationLogsTableCreateCompanionBuilder,
          $$ExpiryNotificationLogsTableUpdateCompanionBuilder,
          (
            ExpiryNotificationLog,
            BaseReferences<
              _$AppDatabase,
              $ExpiryNotificationLogsTable,
              ExpiryNotificationLog
            >,
          ),
          ExpiryNotificationLog,
          PrefetchHooks Function()
        > {
  $$ExpiryNotificationLogsTableTableManager(
    _$AppDatabase db,
    $ExpiryNotificationLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpiryNotificationLogsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExpiryNotificationLogsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExpiryNotificationLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                Value<int> medicineId = const Value.absent(),
                Value<String> reminderType = const Value.absent(),
                Value<DateTime> scheduledFor = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> localeCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpiryNotificationLogsCompanion(
                id: id,
                notificationId: notificationId,
                medicineId: medicineId,
                reminderType: reminderType,
                scheduledFor: scheduledFor,
                title: title,
                body: body,
                localeCode: localeCode,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int notificationId,
                required int medicineId,
                required String reminderType,
                required DateTime scheduledFor,
                required String title,
                required String body,
                Value<String> localeCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ExpiryNotificationLogsCompanion.insert(
                id: id,
                notificationId: notificationId,
                medicineId: medicineId,
                reminderType: reminderType,
                scheduledFor: scheduledFor,
                title: title,
                body: body,
                localeCode: localeCode,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExpiryNotificationLogsTable,
                    ExpiryNotificationLog
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpiryNotificationLogsTable,
                    ExpiryNotificationLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpiryNotificationLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpiryNotificationLogsTable,
      ExpiryNotificationLog,
      $$ExpiryNotificationLogsTableFilterComposer,
      $$ExpiryNotificationLogsTableOrderingComposer,
      $$ExpiryNotificationLogsTableAnnotationComposer,
      $$ExpiryNotificationLogsTableCreateCompanionBuilder,
      $$ExpiryNotificationLogsTableUpdateCompanionBuilder,
      (
        ExpiryNotificationLog,
        BaseReferences<
          _$AppDatabase,
          $ExpiryNotificationLogsTable,
          ExpiryNotificationLog
        >,
      ),
      ExpiryNotificationLog,
      PrefetchHooks Function()
    >;
typedef $$VerificationHistoryTableCreateCompanionBuilder =
    VerificationHistoryCompanion Function({
      Value<int> id,
      Value<String> medicineName,
      Value<String> manufacturer,
      required String batchNumber,
      Value<String?> mfgDate,
      Value<String?> expiryDate,
      required String status,
      required String explanation,
      Value<String> ocrRawText,
      Value<String?> alertType,
      Value<String?> alertDate,
      Value<String?> sourceDocument,
      Value<String?> sourceOrganisation,
      Value<String?> sourceDocumentUrl,
      Value<String> alertDatasetVersion,
      Value<DateTime?> alertLastUpdatedAt,
      Value<bool> isSampleAlert,
      Value<DateTime> verifiedAt,
    });
typedef $$VerificationHistoryTableUpdateCompanionBuilder =
    VerificationHistoryCompanion Function({
      Value<int> id,
      Value<String> medicineName,
      Value<String> manufacturer,
      Value<String> batchNumber,
      Value<String?> mfgDate,
      Value<String?> expiryDate,
      Value<String> status,
      Value<String> explanation,
      Value<String> ocrRawText,
      Value<String?> alertType,
      Value<String?> alertDate,
      Value<String?> sourceDocument,
      Value<String?> sourceOrganisation,
      Value<String?> sourceDocumentUrl,
      Value<String> alertDatasetVersion,
      Value<DateTime?> alertLastUpdatedAt,
      Value<bool> isSampleAlert,
      Value<DateTime> verifiedAt,
    });

class $$VerificationHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $VerificationHistoryTable> {
  $$VerificationHistoryTableFilterComposer({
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

  ColumnFilters<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocrRawText => $composableBuilder(
    column: $table.ocrRawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertDate => $composableBuilder(
    column: $table.alertDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertDatasetVersion => $composableBuilder(
    column: $table.alertDatasetVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get alertLastUpdatedAt => $composableBuilder(
    column: $table.alertLastUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSampleAlert => $composableBuilder(
    column: $table.isSampleAlert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VerificationHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $VerificationHistoryTable> {
  $$VerificationHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mfgDate => $composableBuilder(
    column: $table.mfgDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocrRawText => $composableBuilder(
    column: $table.ocrRawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertDate => $composableBuilder(
    column: $table.alertDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertDatasetVersion => $composableBuilder(
    column: $table.alertDatasetVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get alertLastUpdatedAt => $composableBuilder(
    column: $table.alertLastUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSampleAlert => $composableBuilder(
    column: $table.isSampleAlert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VerificationHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $VerificationHistoryTable> {
  $$VerificationHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get medicineName => $composableBuilder(
    column: $table.medicineName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get batchNumber => $composableBuilder(
    column: $table.batchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mfgDate =>
      $composableBuilder(column: $table.mfgDate, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ocrRawText => $composableBuilder(
    column: $table.ocrRawText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertType =>
      $composableBuilder(column: $table.alertType, builder: (column) => column);

  GeneratedColumn<String> get alertDate =>
      $composableBuilder(column: $table.alertDate, builder: (column) => column);

  GeneratedColumn<String> get sourceDocument => $composableBuilder(
    column: $table.sourceDocument,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceOrganisation => $composableBuilder(
    column: $table.sourceOrganisation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceDocumentUrl => $composableBuilder(
    column: $table.sourceDocumentUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertDatasetVersion => $composableBuilder(
    column: $table.alertDatasetVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get alertLastUpdatedAt => $composableBuilder(
    column: $table.alertLastUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSampleAlert => $composableBuilder(
    column: $table.isSampleAlert,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );
}

class $$VerificationHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VerificationHistoryTable,
          VerificationHistoryData,
          $$VerificationHistoryTableFilterComposer,
          $$VerificationHistoryTableOrderingComposer,
          $$VerificationHistoryTableAnnotationComposer,
          $$VerificationHistoryTableCreateCompanionBuilder,
          $$VerificationHistoryTableUpdateCompanionBuilder,
          (
            VerificationHistoryData,
            BaseReferences<
              _$AppDatabase,
              $VerificationHistoryTable,
              VerificationHistoryData
            >,
          ),
          VerificationHistoryData,
          PrefetchHooks Function()
        > {
  $$VerificationHistoryTableTableManager(
    _$AppDatabase db,
    $VerificationHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VerificationHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VerificationHistoryTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VerificationHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> medicineName = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<String> batchNumber = const Value.absent(),
                Value<String?> mfgDate = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String> ocrRawText = const Value.absent(),
                Value<String?> alertType = const Value.absent(),
                Value<String?> alertDate = const Value.absent(),
                Value<String?> sourceDocument = const Value.absent(),
                Value<String?> sourceOrganisation = const Value.absent(),
                Value<String?> sourceDocumentUrl = const Value.absent(),
                Value<String> alertDatasetVersion = const Value.absent(),
                Value<DateTime?> alertLastUpdatedAt = const Value.absent(),
                Value<bool> isSampleAlert = const Value.absent(),
                Value<DateTime> verifiedAt = const Value.absent(),
              }) => VerificationHistoryCompanion(
                id: id,
                medicineName: medicineName,
                manufacturer: manufacturer,
                batchNumber: batchNumber,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                status: status,
                explanation: explanation,
                ocrRawText: ocrRawText,
                alertType: alertType,
                alertDate: alertDate,
                sourceDocument: sourceDocument,
                sourceOrganisation: sourceOrganisation,
                sourceDocumentUrl: sourceDocumentUrl,
                alertDatasetVersion: alertDatasetVersion,
                alertLastUpdatedAt: alertLastUpdatedAt,
                isSampleAlert: isSampleAlert,
                verifiedAt: verifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> medicineName = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                required String batchNumber,
                Value<String?> mfgDate = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                required String status,
                required String explanation,
                Value<String> ocrRawText = const Value.absent(),
                Value<String?> alertType = const Value.absent(),
                Value<String?> alertDate = const Value.absent(),
                Value<String?> sourceDocument = const Value.absent(),
                Value<String?> sourceOrganisation = const Value.absent(),
                Value<String?> sourceDocumentUrl = const Value.absent(),
                Value<String> alertDatasetVersion = const Value.absent(),
                Value<DateTime?> alertLastUpdatedAt = const Value.absent(),
                Value<bool> isSampleAlert = const Value.absent(),
                Value<DateTime> verifiedAt = const Value.absent(),
              }) => VerificationHistoryCompanion.insert(
                id: id,
                medicineName: medicineName,
                manufacturer: manufacturer,
                batchNumber: batchNumber,
                mfgDate: mfgDate,
                expiryDate: expiryDate,
                status: status,
                explanation: explanation,
                ocrRawText: ocrRawText,
                alertType: alertType,
                alertDate: alertDate,
                sourceDocument: sourceDocument,
                sourceOrganisation: sourceOrganisation,
                sourceDocumentUrl: sourceDocumentUrl,
                alertDatasetVersion: alertDatasetVersion,
                alertLastUpdatedAt: alertLastUpdatedAt,
                isSampleAlert: isSampleAlert,
                verifiedAt: verifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VerificationHistoryTable,
                    VerificationHistoryData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VerificationHistoryTable,
                    VerificationHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VerificationHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VerificationHistoryTable,
      VerificationHistoryData,
      $$VerificationHistoryTableFilterComposer,
      $$VerificationHistoryTableOrderingComposer,
      $$VerificationHistoryTableAnnotationComposer,
      $$VerificationHistoryTableCreateCompanionBuilder,
      $$VerificationHistoryTableUpdateCompanionBuilder,
      (
        VerificationHistoryData,
        BaseReferences<
          _$AppDatabase,
          $VerificationHistoryTable,
          VerificationHistoryData
        >,
      ),
      VerificationHistoryData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db, _db.suppliers);
  $$MedicineAlertsTableTableManager get medicineAlerts =>
      $$MedicineAlertsTableTableManager(_db, _db.medicineAlerts);
  $$AlertDatabaseUpdatesTableTableManager get alertDatabaseUpdates =>
      $$AlertDatabaseUpdatesTableTableManager(_db, _db.alertDatabaseUpdates);
  $$ExpiryNotificationLogsTableTableManager get expiryNotificationLogs =>
      $$ExpiryNotificationLogsTableTableManager(
        _db,
        _db.expiryNotificationLogs,
      );
  $$VerificationHistoryTableTableManager get verificationHistory =>
      $$VerificationHistoryTableTableManager(_db, _db.verificationHistory);
}
