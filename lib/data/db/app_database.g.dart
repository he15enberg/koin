// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TxnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _txnIdMeta = const VerificationMeta('txnId');
  @override
  late final GeneratedColumn<String> txnId = GeneratedColumn<String>(
    'txn_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smsKeyMeta = const VerificationMeta('smsKey');
  @override
  late final GeneratedColumn<String> smsKey = GeneratedColumn<String>(
    'sms_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportedBankMeta = const VerificationMeta(
    'reportedBank',
  );
  @override
  late final GeneratedColumn<String> reportedBank = GeneratedColumn<String>(
    'reported_bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountLast4Meta = const VerificationMeta(
    'accountLast4',
  );
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
    'account_last4',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toAccountMeta = const VerificationMeta(
    'toAccount',
  );
  @override
  late final GeneratedColumn<String> toAccount = GeneratedColumn<String>(
    'to_account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payeeMeta = const VerificationMeta('payee');
  @override
  late final GeneratedColumn<String> payee = GeneratedColumn<String>(
    'payee',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payeeKeyMeta = const VerificationMeta(
    'payeeKey',
  );
  @override
  late final GeneratedColumn<String> payeeKey = GeneratedColumn<String>(
    'payee_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payeeTypeMeta = const VerificationMeta(
    'payeeType',
  );
  @override
  late final GeneratedColumn<String> payeeType = GeneratedColumn<String>(
    'payee_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _merchantRawMeta = const VerificationMeta(
    'merchantRaw',
  );
  @override
  late final GeneratedColumn<String> merchantRaw = GeneratedColumn<String>(
    'merchant_raw',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vpaMeta = const VerificationMeta('vpa');
  @override
  late final GeneratedColumn<String> vpa = GeneratedColumn<String>(
    'vpa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refPartialMeta = const VerificationMeta(
    'refPartial',
  );
  @override
  late final GeneratedColumn<bool> refPartial = GeneratedColumn<bool>(
    'ref_partial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ref_partial" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableMinorMeta = const VerificationMeta(
    'availableMinor',
  );
  @override
  late final GeneratedColumn<int> availableMinor = GeneratedColumn<int>(
    'available_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditLimitMinorMeta = const VerificationMeta(
    'creditLimitMinor',
  );
  @override
  late final GeneratedColumn<int> creditLimitMinor = GeneratedColumn<int>(
    'credit_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFromCardMeta = const VerificationMeta(
    'isFromCard',
  );
  @override
  late final GeneratedColumn<bool> isFromCard = GeneratedColumn<bool>(
    'is_from_card',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_from_card" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _txnDateMeta = const VerificationMeta(
    'txnDate',
  );
  @override
  late final GeneratedColumn<String> txnDate = GeneratedColumn<String>(
    'txn_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _txnAtMeta = const VerificationMeta('txnAt');
  @override
  late final GeneratedColumn<int> txnAt = GeneratedColumn<int>(
    'txn_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateSourceMeta = const VerificationMeta(
    'dateSource',
  );
  @override
  late final GeneratedColumn<String> dateSource = GeneratedColumn<String>(
    'date_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('body'),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _templateMeta = const VerificationMeta(
    'template',
  );
  @override
  late final GeneratedColumn<String> template = GeneratedColumn<String>(
    'template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smsBodyMeta = const VerificationMeta(
    'smsBody',
  );
  @override
  late final GeneratedColumn<String> smsBody = GeneratedColumn<String>(
    'sms_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _smsTimestampMsMeta = const VerificationMeta(
    'smsTimestampMs',
  );
  @override
  late final GeneratedColumn<int> smsTimestampMs = GeneratedColumn<int>(
    'sms_timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _categoryUserMeta = const VerificationMeta(
    'categoryUser',
  );
  @override
  late final GeneratedColumn<String> categoryUser = GeneratedColumn<String>(
    'category_user',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _excludedMeta = const VerificationMeta(
    'excluded',
  );
  @override
  late final GeneratedColumn<bool> excluded = GeneratedColumn<bool>(
    'excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    txnId,
    smsKey,
    direction,
    type,
    amountMinor,
    currency,
    bank,
    reportedBank,
    accountLast4,
    toAccount,
    payee,
    payeeKey,
    payeeType,
    merchantRaw,
    vpa,
    reference,
    refPartial,
    balanceMinor,
    availableMinor,
    creditLimitMinor,
    channel,
    isFromCard,
    txnDate,
    txnAt,
    dateSource,
    category,
    confidence,
    template,
    sender,
    smsBody,
    smsTimestampMs,
    categoryUser,
    notes,
    tags,
    excluded,
    lat,
    lng,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TxnRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('txn_id')) {
      context.handle(
        _txnIdMeta,
        txnId.isAcceptableOrUnknown(data['txn_id']!, _txnIdMeta),
      );
    } else if (isInserting) {
      context.missing(_txnIdMeta);
    }
    if (data.containsKey('sms_key')) {
      context.handle(
        _smsKeyMeta,
        smsKey.isAcceptableOrUnknown(data['sms_key']!, _smsKeyMeta),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    } else if (isInserting) {
      context.missing(_bankMeta);
    }
    if (data.containsKey('reported_bank')) {
      context.handle(
        _reportedBankMeta,
        reportedBank.isAcceptableOrUnknown(
          data['reported_bank']!,
          _reportedBankMeta,
        ),
      );
    }
    if (data.containsKey('account_last4')) {
      context.handle(
        _accountLast4Meta,
        accountLast4.isAcceptableOrUnknown(
          data['account_last4']!,
          _accountLast4Meta,
        ),
      );
    }
    if (data.containsKey('to_account')) {
      context.handle(
        _toAccountMeta,
        toAccount.isAcceptableOrUnknown(data['to_account']!, _toAccountMeta),
      );
    }
    if (data.containsKey('payee')) {
      context.handle(
        _payeeMeta,
        payee.isAcceptableOrUnknown(data['payee']!, _payeeMeta),
      );
    }
    if (data.containsKey('payee_key')) {
      context.handle(
        _payeeKeyMeta,
        payeeKey.isAcceptableOrUnknown(data['payee_key']!, _payeeKeyMeta),
      );
    }
    if (data.containsKey('payee_type')) {
      context.handle(
        _payeeTypeMeta,
        payeeType.isAcceptableOrUnknown(data['payee_type']!, _payeeTypeMeta),
      );
    }
    if (data.containsKey('merchant_raw')) {
      context.handle(
        _merchantRawMeta,
        merchantRaw.isAcceptableOrUnknown(
          data['merchant_raw']!,
          _merchantRawMeta,
        ),
      );
    }
    if (data.containsKey('vpa')) {
      context.handle(
        _vpaMeta,
        vpa.isAcceptableOrUnknown(data['vpa']!, _vpaMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('ref_partial')) {
      context.handle(
        _refPartialMeta,
        refPartial.isAcceptableOrUnknown(data['ref_partial']!, _refPartialMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('available_minor')) {
      context.handle(
        _availableMinorMeta,
        availableMinor.isAcceptableOrUnknown(
          data['available_minor']!,
          _availableMinorMeta,
        ),
      );
    }
    if (data.containsKey('credit_limit_minor')) {
      context.handle(
        _creditLimitMinorMeta,
        creditLimitMinor.isAcceptableOrUnknown(
          data['credit_limit_minor']!,
          _creditLimitMinorMeta,
        ),
      );
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    }
    if (data.containsKey('is_from_card')) {
      context.handle(
        _isFromCardMeta,
        isFromCard.isAcceptableOrUnknown(
          data['is_from_card']!,
          _isFromCardMeta,
        ),
      );
    }
    if (data.containsKey('txn_date')) {
      context.handle(
        _txnDateMeta,
        txnDate.isAcceptableOrUnknown(data['txn_date']!, _txnDateMeta),
      );
    }
    if (data.containsKey('txn_at')) {
      context.handle(
        _txnAtMeta,
        txnAt.isAcceptableOrUnknown(data['txn_at']!, _txnAtMeta),
      );
    } else if (isInserting) {
      context.missing(_txnAtMeta);
    }
    if (data.containsKey('date_source')) {
      context.handle(
        _dateSourceMeta,
        dateSource.isAcceptableOrUnknown(data['date_source']!, _dateSourceMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('sms_body')) {
      context.handle(
        _smsBodyMeta,
        smsBody.isAcceptableOrUnknown(data['sms_body']!, _smsBodyMeta),
      );
    } else if (isInserting) {
      context.missing(_smsBodyMeta);
    }
    if (data.containsKey('sms_timestamp_ms')) {
      context.handle(
        _smsTimestampMsMeta,
        smsTimestampMs.isAcceptableOrUnknown(
          data['sms_timestamp_ms']!,
          _smsTimestampMsMeta,
        ),
      );
    }
    if (data.containsKey('category_user')) {
      context.handle(
        _categoryUserMeta,
        categoryUser.isAcceptableOrUnknown(
          data['category_user']!,
          _categoryUserMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('excluded')) {
      context.handle(
        _excludedMeta,
        excluded.isAcceptableOrUnknown(data['excluded']!, _excludedMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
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
  Set<GeneratedColumn> get $primaryKey => {txnId};
  @override
  TxnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TxnRow(
      txnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}txn_id'],
      )!,
      smsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_key'],
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      reportedBank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_bank'],
      ),
      accountLast4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_last4'],
      ),
      toAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account'],
      ),
      payee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee'],
      ),
      payeeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_key'],
      ),
      payeeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_type'],
      )!,
      merchantRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_raw'],
      ),
      vpa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vpa'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      refPartial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ref_partial'],
      )!,
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      ),
      availableMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_minor'],
      ),
      creditLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_minor'],
      ),
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      ),
      isFromCard: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_from_card'],
      )!,
      txnDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}txn_date'],
      ),
      txnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}txn_at'],
      )!,
      dateSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_source'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template'],
      ),
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      smsBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_body'],
      )!,
      smsTimestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sms_timestamp_ms'],
      )!,
      categoryUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_user'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      excluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excluded'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class TxnRow extends DataClass implements Insertable<TxnRow> {
  final String txnId;
  final String? smsKey;
  final String direction;
  final String type;
  final int amountMinor;
  final String currency;
  final String bank;
  final String? reportedBank;
  final String? accountLast4;
  final String? toAccount;
  final String? payee;
  final String? payeeKey;
  final String payeeType;
  final String? merchantRaw;
  final String? vpa;
  final String? reference;
  final bool refPartial;
  final int? balanceMinor;
  final int? availableMinor;
  final int? creditLimitMinor;
  final String? channel;
  final bool isFromCard;
  final String? txnDate;
  final int txnAt;
  final String dateSource;
  final String? category;
  final double confidence;
  final String? template;
  final String sender;
  final String smsBody;
  final int smsTimestampMs;
  final String? categoryUser;
  final String? notes;
  final String tags;
  final bool excluded;
  final double? lat;
  final double? lng;
  final int createdAt;
  final int updatedAt;
  const TxnRow({
    required this.txnId,
    this.smsKey,
    required this.direction,
    required this.type,
    required this.amountMinor,
    required this.currency,
    required this.bank,
    this.reportedBank,
    this.accountLast4,
    this.toAccount,
    this.payee,
    this.payeeKey,
    required this.payeeType,
    this.merchantRaw,
    this.vpa,
    this.reference,
    required this.refPartial,
    this.balanceMinor,
    this.availableMinor,
    this.creditLimitMinor,
    this.channel,
    required this.isFromCard,
    this.txnDate,
    required this.txnAt,
    required this.dateSource,
    this.category,
    required this.confidence,
    this.template,
    required this.sender,
    required this.smsBody,
    required this.smsTimestampMs,
    this.categoryUser,
    this.notes,
    required this.tags,
    required this.excluded,
    this.lat,
    this.lng,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['txn_id'] = Variable<String>(txnId);
    if (!nullToAbsent || smsKey != null) {
      map['sms_key'] = Variable<String>(smsKey);
    }
    map['direction'] = Variable<String>(direction);
    map['type'] = Variable<String>(type);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['currency'] = Variable<String>(currency);
    map['bank'] = Variable<String>(bank);
    if (!nullToAbsent || reportedBank != null) {
      map['reported_bank'] = Variable<String>(reportedBank);
    }
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    if (!nullToAbsent || toAccount != null) {
      map['to_account'] = Variable<String>(toAccount);
    }
    if (!nullToAbsent || payee != null) {
      map['payee'] = Variable<String>(payee);
    }
    if (!nullToAbsent || payeeKey != null) {
      map['payee_key'] = Variable<String>(payeeKey);
    }
    map['payee_type'] = Variable<String>(payeeType);
    if (!nullToAbsent || merchantRaw != null) {
      map['merchant_raw'] = Variable<String>(merchantRaw);
    }
    if (!nullToAbsent || vpa != null) {
      map['vpa'] = Variable<String>(vpa);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['ref_partial'] = Variable<bool>(refPartial);
    if (!nullToAbsent || balanceMinor != null) {
      map['balance_minor'] = Variable<int>(balanceMinor);
    }
    if (!nullToAbsent || availableMinor != null) {
      map['available_minor'] = Variable<int>(availableMinor);
    }
    if (!nullToAbsent || creditLimitMinor != null) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor);
    }
    if (!nullToAbsent || channel != null) {
      map['channel'] = Variable<String>(channel);
    }
    map['is_from_card'] = Variable<bool>(isFromCard);
    if (!nullToAbsent || txnDate != null) {
      map['txn_date'] = Variable<String>(txnDate);
    }
    map['txn_at'] = Variable<int>(txnAt);
    map['date_source'] = Variable<String>(dateSource);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['confidence'] = Variable<double>(confidence);
    if (!nullToAbsent || template != null) {
      map['template'] = Variable<String>(template);
    }
    map['sender'] = Variable<String>(sender);
    map['sms_body'] = Variable<String>(smsBody);
    map['sms_timestamp_ms'] = Variable<int>(smsTimestampMs);
    if (!nullToAbsent || categoryUser != null) {
      map['category_user'] = Variable<String>(categoryUser);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['tags'] = Variable<String>(tags);
    map['excluded'] = Variable<bool>(excluded);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      txnId: Value(txnId),
      smsKey: smsKey == null && nullToAbsent
          ? const Value.absent()
          : Value(smsKey),
      direction: Value(direction),
      type: Value(type),
      amountMinor: Value(amountMinor),
      currency: Value(currency),
      bank: Value(bank),
      reportedBank: reportedBank == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedBank),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      toAccount: toAccount == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccount),
      payee: payee == null && nullToAbsent
          ? const Value.absent()
          : Value(payee),
      payeeKey: payeeKey == null && nullToAbsent
          ? const Value.absent()
          : Value(payeeKey),
      payeeType: Value(payeeType),
      merchantRaw: merchantRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(merchantRaw),
      vpa: vpa == null && nullToAbsent ? const Value.absent() : Value(vpa),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      refPartial: Value(refPartial),
      balanceMinor: balanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceMinor),
      availableMinor: availableMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(availableMinor),
      creditLimitMinor: creditLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitMinor),
      channel: channel == null && nullToAbsent
          ? const Value.absent()
          : Value(channel),
      isFromCard: Value(isFromCard),
      txnDate: txnDate == null && nullToAbsent
          ? const Value.absent()
          : Value(txnDate),
      txnAt: Value(txnAt),
      dateSource: Value(dateSource),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      confidence: Value(confidence),
      template: template == null && nullToAbsent
          ? const Value.absent()
          : Value(template),
      sender: Value(sender),
      smsBody: Value(smsBody),
      smsTimestampMs: Value(smsTimestampMs),
      categoryUser: categoryUser == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryUser),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      tags: Value(tags),
      excluded: Value(excluded),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TxnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TxnRow(
      txnId: serializer.fromJson<String>(json['txnId']),
      smsKey: serializer.fromJson<String?>(json['smsKey']),
      direction: serializer.fromJson<String>(json['direction']),
      type: serializer.fromJson<String>(json['type']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      bank: serializer.fromJson<String>(json['bank']),
      reportedBank: serializer.fromJson<String?>(json['reportedBank']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      toAccount: serializer.fromJson<String?>(json['toAccount']),
      payee: serializer.fromJson<String?>(json['payee']),
      payeeKey: serializer.fromJson<String?>(json['payeeKey']),
      payeeType: serializer.fromJson<String>(json['payeeType']),
      merchantRaw: serializer.fromJson<String?>(json['merchantRaw']),
      vpa: serializer.fromJson<String?>(json['vpa']),
      reference: serializer.fromJson<String?>(json['reference']),
      refPartial: serializer.fromJson<bool>(json['refPartial']),
      balanceMinor: serializer.fromJson<int?>(json['balanceMinor']),
      availableMinor: serializer.fromJson<int?>(json['availableMinor']),
      creditLimitMinor: serializer.fromJson<int?>(json['creditLimitMinor']),
      channel: serializer.fromJson<String?>(json['channel']),
      isFromCard: serializer.fromJson<bool>(json['isFromCard']),
      txnDate: serializer.fromJson<String?>(json['txnDate']),
      txnAt: serializer.fromJson<int>(json['txnAt']),
      dateSource: serializer.fromJson<String>(json['dateSource']),
      category: serializer.fromJson<String?>(json['category']),
      confidence: serializer.fromJson<double>(json['confidence']),
      template: serializer.fromJson<String?>(json['template']),
      sender: serializer.fromJson<String>(json['sender']),
      smsBody: serializer.fromJson<String>(json['smsBody']),
      smsTimestampMs: serializer.fromJson<int>(json['smsTimestampMs']),
      categoryUser: serializer.fromJson<String?>(json['categoryUser']),
      notes: serializer.fromJson<String?>(json['notes']),
      tags: serializer.fromJson<String>(json['tags']),
      excluded: serializer.fromJson<bool>(json['excluded']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'txnId': serializer.toJson<String>(txnId),
      'smsKey': serializer.toJson<String?>(smsKey),
      'direction': serializer.toJson<String>(direction),
      'type': serializer.toJson<String>(type),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'currency': serializer.toJson<String>(currency),
      'bank': serializer.toJson<String>(bank),
      'reportedBank': serializer.toJson<String?>(reportedBank),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'toAccount': serializer.toJson<String?>(toAccount),
      'payee': serializer.toJson<String?>(payee),
      'payeeKey': serializer.toJson<String?>(payeeKey),
      'payeeType': serializer.toJson<String>(payeeType),
      'merchantRaw': serializer.toJson<String?>(merchantRaw),
      'vpa': serializer.toJson<String?>(vpa),
      'reference': serializer.toJson<String?>(reference),
      'refPartial': serializer.toJson<bool>(refPartial),
      'balanceMinor': serializer.toJson<int?>(balanceMinor),
      'availableMinor': serializer.toJson<int?>(availableMinor),
      'creditLimitMinor': serializer.toJson<int?>(creditLimitMinor),
      'channel': serializer.toJson<String?>(channel),
      'isFromCard': serializer.toJson<bool>(isFromCard),
      'txnDate': serializer.toJson<String?>(txnDate),
      'txnAt': serializer.toJson<int>(txnAt),
      'dateSource': serializer.toJson<String>(dateSource),
      'category': serializer.toJson<String?>(category),
      'confidence': serializer.toJson<double>(confidence),
      'template': serializer.toJson<String?>(template),
      'sender': serializer.toJson<String>(sender),
      'smsBody': serializer.toJson<String>(smsBody),
      'smsTimestampMs': serializer.toJson<int>(smsTimestampMs),
      'categoryUser': serializer.toJson<String?>(categoryUser),
      'notes': serializer.toJson<String?>(notes),
      'tags': serializer.toJson<String>(tags),
      'excluded': serializer.toJson<bool>(excluded),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TxnRow copyWith({
    String? txnId,
    Value<String?> smsKey = const Value.absent(),
    String? direction,
    String? type,
    int? amountMinor,
    String? currency,
    String? bank,
    Value<String?> reportedBank = const Value.absent(),
    Value<String?> accountLast4 = const Value.absent(),
    Value<String?> toAccount = const Value.absent(),
    Value<String?> payee = const Value.absent(),
    Value<String?> payeeKey = const Value.absent(),
    String? payeeType,
    Value<String?> merchantRaw = const Value.absent(),
    Value<String?> vpa = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    bool? refPartial,
    Value<int?> balanceMinor = const Value.absent(),
    Value<int?> availableMinor = const Value.absent(),
    Value<int?> creditLimitMinor = const Value.absent(),
    Value<String?> channel = const Value.absent(),
    bool? isFromCard,
    Value<String?> txnDate = const Value.absent(),
    int? txnAt,
    String? dateSource,
    Value<String?> category = const Value.absent(),
    double? confidence,
    Value<String?> template = const Value.absent(),
    String? sender,
    String? smsBody,
    int? smsTimestampMs,
    Value<String?> categoryUser = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? tags,
    bool? excluded,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => TxnRow(
    txnId: txnId ?? this.txnId,
    smsKey: smsKey.present ? smsKey.value : this.smsKey,
    direction: direction ?? this.direction,
    type: type ?? this.type,
    amountMinor: amountMinor ?? this.amountMinor,
    currency: currency ?? this.currency,
    bank: bank ?? this.bank,
    reportedBank: reportedBank.present ? reportedBank.value : this.reportedBank,
    accountLast4: accountLast4.present ? accountLast4.value : this.accountLast4,
    toAccount: toAccount.present ? toAccount.value : this.toAccount,
    payee: payee.present ? payee.value : this.payee,
    payeeKey: payeeKey.present ? payeeKey.value : this.payeeKey,
    payeeType: payeeType ?? this.payeeType,
    merchantRaw: merchantRaw.present ? merchantRaw.value : this.merchantRaw,
    vpa: vpa.present ? vpa.value : this.vpa,
    reference: reference.present ? reference.value : this.reference,
    refPartial: refPartial ?? this.refPartial,
    balanceMinor: balanceMinor.present ? balanceMinor.value : this.balanceMinor,
    availableMinor: availableMinor.present
        ? availableMinor.value
        : this.availableMinor,
    creditLimitMinor: creditLimitMinor.present
        ? creditLimitMinor.value
        : this.creditLimitMinor,
    channel: channel.present ? channel.value : this.channel,
    isFromCard: isFromCard ?? this.isFromCard,
    txnDate: txnDate.present ? txnDate.value : this.txnDate,
    txnAt: txnAt ?? this.txnAt,
    dateSource: dateSource ?? this.dateSource,
    category: category.present ? category.value : this.category,
    confidence: confidence ?? this.confidence,
    template: template.present ? template.value : this.template,
    sender: sender ?? this.sender,
    smsBody: smsBody ?? this.smsBody,
    smsTimestampMs: smsTimestampMs ?? this.smsTimestampMs,
    categoryUser: categoryUser.present ? categoryUser.value : this.categoryUser,
    notes: notes.present ? notes.value : this.notes,
    tags: tags ?? this.tags,
    excluded: excluded ?? this.excluded,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TxnRow copyWithCompanion(TransactionsCompanion data) {
    return TxnRow(
      txnId: data.txnId.present ? data.txnId.value : this.txnId,
      smsKey: data.smsKey.present ? data.smsKey.value : this.smsKey,
      direction: data.direction.present ? data.direction.value : this.direction,
      type: data.type.present ? data.type.value : this.type,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      bank: data.bank.present ? data.bank.value : this.bank,
      reportedBank: data.reportedBank.present
          ? data.reportedBank.value
          : this.reportedBank,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      toAccount: data.toAccount.present ? data.toAccount.value : this.toAccount,
      payee: data.payee.present ? data.payee.value : this.payee,
      payeeKey: data.payeeKey.present ? data.payeeKey.value : this.payeeKey,
      payeeType: data.payeeType.present ? data.payeeType.value : this.payeeType,
      merchantRaw: data.merchantRaw.present
          ? data.merchantRaw.value
          : this.merchantRaw,
      vpa: data.vpa.present ? data.vpa.value : this.vpa,
      reference: data.reference.present ? data.reference.value : this.reference,
      refPartial: data.refPartial.present
          ? data.refPartial.value
          : this.refPartial,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      availableMinor: data.availableMinor.present
          ? data.availableMinor.value
          : this.availableMinor,
      creditLimitMinor: data.creditLimitMinor.present
          ? data.creditLimitMinor.value
          : this.creditLimitMinor,
      channel: data.channel.present ? data.channel.value : this.channel,
      isFromCard: data.isFromCard.present
          ? data.isFromCard.value
          : this.isFromCard,
      txnDate: data.txnDate.present ? data.txnDate.value : this.txnDate,
      txnAt: data.txnAt.present ? data.txnAt.value : this.txnAt,
      dateSource: data.dateSource.present
          ? data.dateSource.value
          : this.dateSource,
      category: data.category.present ? data.category.value : this.category,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      template: data.template.present ? data.template.value : this.template,
      sender: data.sender.present ? data.sender.value : this.sender,
      smsBody: data.smsBody.present ? data.smsBody.value : this.smsBody,
      smsTimestampMs: data.smsTimestampMs.present
          ? data.smsTimestampMs.value
          : this.smsTimestampMs,
      categoryUser: data.categoryUser.present
          ? data.categoryUser.value
          : this.categoryUser,
      notes: data.notes.present ? data.notes.value : this.notes,
      tags: data.tags.present ? data.tags.value : this.tags,
      excluded: data.excluded.present ? data.excluded.value : this.excluded,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TxnRow(')
          ..write('txnId: $txnId, ')
          ..write('smsKey: $smsKey, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('bank: $bank, ')
          ..write('reportedBank: $reportedBank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('toAccount: $toAccount, ')
          ..write('payee: $payee, ')
          ..write('payeeKey: $payeeKey, ')
          ..write('payeeType: $payeeType, ')
          ..write('merchantRaw: $merchantRaw, ')
          ..write('vpa: $vpa, ')
          ..write('reference: $reference, ')
          ..write('refPartial: $refPartial, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('channel: $channel, ')
          ..write('isFromCard: $isFromCard, ')
          ..write('txnDate: $txnDate, ')
          ..write('txnAt: $txnAt, ')
          ..write('dateSource: $dateSource, ')
          ..write('category: $category, ')
          ..write('confidence: $confidence, ')
          ..write('template: $template, ')
          ..write('sender: $sender, ')
          ..write('smsBody: $smsBody, ')
          ..write('smsTimestampMs: $smsTimestampMs, ')
          ..write('categoryUser: $categoryUser, ')
          ..write('notes: $notes, ')
          ..write('tags: $tags, ')
          ..write('excluded: $excluded, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    txnId,
    smsKey,
    direction,
    type,
    amountMinor,
    currency,
    bank,
    reportedBank,
    accountLast4,
    toAccount,
    payee,
    payeeKey,
    payeeType,
    merchantRaw,
    vpa,
    reference,
    refPartial,
    balanceMinor,
    availableMinor,
    creditLimitMinor,
    channel,
    isFromCard,
    txnDate,
    txnAt,
    dateSource,
    category,
    confidence,
    template,
    sender,
    smsBody,
    smsTimestampMs,
    categoryUser,
    notes,
    tags,
    excluded,
    lat,
    lng,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TxnRow &&
          other.txnId == this.txnId &&
          other.smsKey == this.smsKey &&
          other.direction == this.direction &&
          other.type == this.type &&
          other.amountMinor == this.amountMinor &&
          other.currency == this.currency &&
          other.bank == this.bank &&
          other.reportedBank == this.reportedBank &&
          other.accountLast4 == this.accountLast4 &&
          other.toAccount == this.toAccount &&
          other.payee == this.payee &&
          other.payeeKey == this.payeeKey &&
          other.payeeType == this.payeeType &&
          other.merchantRaw == this.merchantRaw &&
          other.vpa == this.vpa &&
          other.reference == this.reference &&
          other.refPartial == this.refPartial &&
          other.balanceMinor == this.balanceMinor &&
          other.availableMinor == this.availableMinor &&
          other.creditLimitMinor == this.creditLimitMinor &&
          other.channel == this.channel &&
          other.isFromCard == this.isFromCard &&
          other.txnDate == this.txnDate &&
          other.txnAt == this.txnAt &&
          other.dateSource == this.dateSource &&
          other.category == this.category &&
          other.confidence == this.confidence &&
          other.template == this.template &&
          other.sender == this.sender &&
          other.smsBody == this.smsBody &&
          other.smsTimestampMs == this.smsTimestampMs &&
          other.categoryUser == this.categoryUser &&
          other.notes == this.notes &&
          other.tags == this.tags &&
          other.excluded == this.excluded &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsCompanion extends UpdateCompanion<TxnRow> {
  final Value<String> txnId;
  final Value<String?> smsKey;
  final Value<String> direction;
  final Value<String> type;
  final Value<int> amountMinor;
  final Value<String> currency;
  final Value<String> bank;
  final Value<String?> reportedBank;
  final Value<String?> accountLast4;
  final Value<String?> toAccount;
  final Value<String?> payee;
  final Value<String?> payeeKey;
  final Value<String> payeeType;
  final Value<String?> merchantRaw;
  final Value<String?> vpa;
  final Value<String?> reference;
  final Value<bool> refPartial;
  final Value<int?> balanceMinor;
  final Value<int?> availableMinor;
  final Value<int?> creditLimitMinor;
  final Value<String?> channel;
  final Value<bool> isFromCard;
  final Value<String?> txnDate;
  final Value<int> txnAt;
  final Value<String> dateSource;
  final Value<String?> category;
  final Value<double> confidence;
  final Value<String?> template;
  final Value<String> sender;
  final Value<String> smsBody;
  final Value<int> smsTimestampMs;
  final Value<String?> categoryUser;
  final Value<String?> notes;
  final Value<String> tags;
  final Value<bool> excluded;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.txnId = const Value.absent(),
    this.smsKey = const Value.absent(),
    this.direction = const Value.absent(),
    this.type = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.bank = const Value.absent(),
    this.reportedBank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.toAccount = const Value.absent(),
    this.payee = const Value.absent(),
    this.payeeKey = const Value.absent(),
    this.payeeType = const Value.absent(),
    this.merchantRaw = const Value.absent(),
    this.vpa = const Value.absent(),
    this.reference = const Value.absent(),
    this.refPartial = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.channel = const Value.absent(),
    this.isFromCard = const Value.absent(),
    this.txnDate = const Value.absent(),
    this.txnAt = const Value.absent(),
    this.dateSource = const Value.absent(),
    this.category = const Value.absent(),
    this.confidence = const Value.absent(),
    this.template = const Value.absent(),
    this.sender = const Value.absent(),
    this.smsBody = const Value.absent(),
    this.smsTimestampMs = const Value.absent(),
    this.categoryUser = const Value.absent(),
    this.notes = const Value.absent(),
    this.tags = const Value.absent(),
    this.excluded = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String txnId,
    this.smsKey = const Value.absent(),
    required String direction,
    required String type,
    required int amountMinor,
    this.currency = const Value.absent(),
    required String bank,
    this.reportedBank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.toAccount = const Value.absent(),
    this.payee = const Value.absent(),
    this.payeeKey = const Value.absent(),
    this.payeeType = const Value.absent(),
    this.merchantRaw = const Value.absent(),
    this.vpa = const Value.absent(),
    this.reference = const Value.absent(),
    this.refPartial = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.channel = const Value.absent(),
    this.isFromCard = const Value.absent(),
    this.txnDate = const Value.absent(),
    required int txnAt,
    this.dateSource = const Value.absent(),
    this.category = const Value.absent(),
    this.confidence = const Value.absent(),
    this.template = const Value.absent(),
    required String sender,
    required String smsBody,
    this.smsTimestampMs = const Value.absent(),
    this.categoryUser = const Value.absent(),
    this.notes = const Value.absent(),
    this.tags = const Value.absent(),
    this.excluded = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : txnId = Value(txnId),
       direction = Value(direction),
       type = Value(type),
       amountMinor = Value(amountMinor),
       bank = Value(bank),
       txnAt = Value(txnAt),
       sender = Value(sender),
       smsBody = Value(smsBody),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TxnRow> custom({
    Expression<String>? txnId,
    Expression<String>? smsKey,
    Expression<String>? direction,
    Expression<String>? type,
    Expression<int>? amountMinor,
    Expression<String>? currency,
    Expression<String>? bank,
    Expression<String>? reportedBank,
    Expression<String>? accountLast4,
    Expression<String>? toAccount,
    Expression<String>? payee,
    Expression<String>? payeeKey,
    Expression<String>? payeeType,
    Expression<String>? merchantRaw,
    Expression<String>? vpa,
    Expression<String>? reference,
    Expression<bool>? refPartial,
    Expression<int>? balanceMinor,
    Expression<int>? availableMinor,
    Expression<int>? creditLimitMinor,
    Expression<String>? channel,
    Expression<bool>? isFromCard,
    Expression<String>? txnDate,
    Expression<int>? txnAt,
    Expression<String>? dateSource,
    Expression<String>? category,
    Expression<double>? confidence,
    Expression<String>? template,
    Expression<String>? sender,
    Expression<String>? smsBody,
    Expression<int>? smsTimestampMs,
    Expression<String>? categoryUser,
    Expression<String>? notes,
    Expression<String>? tags,
    Expression<bool>? excluded,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (txnId != null) 'txn_id': txnId,
      if (smsKey != null) 'sms_key': smsKey,
      if (direction != null) 'direction': direction,
      if (type != null) 'type': type,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (currency != null) 'currency': currency,
      if (bank != null) 'bank': bank,
      if (reportedBank != null) 'reported_bank': reportedBank,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (toAccount != null) 'to_account': toAccount,
      if (payee != null) 'payee': payee,
      if (payeeKey != null) 'payee_key': payeeKey,
      if (payeeType != null) 'payee_type': payeeType,
      if (merchantRaw != null) 'merchant_raw': merchantRaw,
      if (vpa != null) 'vpa': vpa,
      if (reference != null) 'reference': reference,
      if (refPartial != null) 'ref_partial': refPartial,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (availableMinor != null) 'available_minor': availableMinor,
      if (creditLimitMinor != null) 'credit_limit_minor': creditLimitMinor,
      if (channel != null) 'channel': channel,
      if (isFromCard != null) 'is_from_card': isFromCard,
      if (txnDate != null) 'txn_date': txnDate,
      if (txnAt != null) 'txn_at': txnAt,
      if (dateSource != null) 'date_source': dateSource,
      if (category != null) 'category': category,
      if (confidence != null) 'confidence': confidence,
      if (template != null) 'template': template,
      if (sender != null) 'sender': sender,
      if (smsBody != null) 'sms_body': smsBody,
      if (smsTimestampMs != null) 'sms_timestamp_ms': smsTimestampMs,
      if (categoryUser != null) 'category_user': categoryUser,
      if (notes != null) 'notes': notes,
      if (tags != null) 'tags': tags,
      if (excluded != null) 'excluded': excluded,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? txnId,
    Value<String?>? smsKey,
    Value<String>? direction,
    Value<String>? type,
    Value<int>? amountMinor,
    Value<String>? currency,
    Value<String>? bank,
    Value<String?>? reportedBank,
    Value<String?>? accountLast4,
    Value<String?>? toAccount,
    Value<String?>? payee,
    Value<String?>? payeeKey,
    Value<String>? payeeType,
    Value<String?>? merchantRaw,
    Value<String?>? vpa,
    Value<String?>? reference,
    Value<bool>? refPartial,
    Value<int?>? balanceMinor,
    Value<int?>? availableMinor,
    Value<int?>? creditLimitMinor,
    Value<String?>? channel,
    Value<bool>? isFromCard,
    Value<String?>? txnDate,
    Value<int>? txnAt,
    Value<String>? dateSource,
    Value<String?>? category,
    Value<double>? confidence,
    Value<String?>? template,
    Value<String>? sender,
    Value<String>? smsBody,
    Value<int>? smsTimestampMs,
    Value<String?>? categoryUser,
    Value<String?>? notes,
    Value<String>? tags,
    Value<bool>? excluded,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      txnId: txnId ?? this.txnId,
      smsKey: smsKey ?? this.smsKey,
      direction: direction ?? this.direction,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      currency: currency ?? this.currency,
      bank: bank ?? this.bank,
      reportedBank: reportedBank ?? this.reportedBank,
      accountLast4: accountLast4 ?? this.accountLast4,
      toAccount: toAccount ?? this.toAccount,
      payee: payee ?? this.payee,
      payeeKey: payeeKey ?? this.payeeKey,
      payeeType: payeeType ?? this.payeeType,
      merchantRaw: merchantRaw ?? this.merchantRaw,
      vpa: vpa ?? this.vpa,
      reference: reference ?? this.reference,
      refPartial: refPartial ?? this.refPartial,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      availableMinor: availableMinor ?? this.availableMinor,
      creditLimitMinor: creditLimitMinor ?? this.creditLimitMinor,
      channel: channel ?? this.channel,
      isFromCard: isFromCard ?? this.isFromCard,
      txnDate: txnDate ?? this.txnDate,
      txnAt: txnAt ?? this.txnAt,
      dateSource: dateSource ?? this.dateSource,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      template: template ?? this.template,
      sender: sender ?? this.sender,
      smsBody: smsBody ?? this.smsBody,
      smsTimestampMs: smsTimestampMs ?? this.smsTimestampMs,
      categoryUser: categoryUser ?? this.categoryUser,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      excluded: excluded ?? this.excluded,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (txnId.present) {
      map['txn_id'] = Variable<String>(txnId.value);
    }
    if (smsKey.present) {
      map['sms_key'] = Variable<String>(smsKey.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (reportedBank.present) {
      map['reported_bank'] = Variable<String>(reportedBank.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (toAccount.present) {
      map['to_account'] = Variable<String>(toAccount.value);
    }
    if (payee.present) {
      map['payee'] = Variable<String>(payee.value);
    }
    if (payeeKey.present) {
      map['payee_key'] = Variable<String>(payeeKey.value);
    }
    if (payeeType.present) {
      map['payee_type'] = Variable<String>(payeeType.value);
    }
    if (merchantRaw.present) {
      map['merchant_raw'] = Variable<String>(merchantRaw.value);
    }
    if (vpa.present) {
      map['vpa'] = Variable<String>(vpa.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (refPartial.present) {
      map['ref_partial'] = Variable<bool>(refPartial.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (availableMinor.present) {
      map['available_minor'] = Variable<int>(availableMinor.value);
    }
    if (creditLimitMinor.present) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (isFromCard.present) {
      map['is_from_card'] = Variable<bool>(isFromCard.value);
    }
    if (txnDate.present) {
      map['txn_date'] = Variable<String>(txnDate.value);
    }
    if (txnAt.present) {
      map['txn_at'] = Variable<int>(txnAt.value);
    }
    if (dateSource.present) {
      map['date_source'] = Variable<String>(dateSource.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (template.present) {
      map['template'] = Variable<String>(template.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (smsBody.present) {
      map['sms_body'] = Variable<String>(smsBody.value);
    }
    if (smsTimestampMs.present) {
      map['sms_timestamp_ms'] = Variable<int>(smsTimestampMs.value);
    }
    if (categoryUser.present) {
      map['category_user'] = Variable<String>(categoryUser.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (excluded.present) {
      map['excluded'] = Variable<bool>(excluded.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('txnId: $txnId, ')
          ..write('smsKey: $smsKey, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('currency: $currency, ')
          ..write('bank: $bank, ')
          ..write('reportedBank: $reportedBank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('toAccount: $toAccount, ')
          ..write('payee: $payee, ')
          ..write('payeeKey: $payeeKey, ')
          ..write('payeeType: $payeeType, ')
          ..write('merchantRaw: $merchantRaw, ')
          ..write('vpa: $vpa, ')
          ..write('reference: $reference, ')
          ..write('refPartial: $refPartial, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('channel: $channel, ')
          ..write('isFromCard: $isFromCard, ')
          ..write('txnDate: $txnDate, ')
          ..write('txnAt: $txnAt, ')
          ..write('dateSource: $dateSource, ')
          ..write('category: $category, ')
          ..write('confidence: $confidence, ')
          ..write('template: $template, ')
          ..write('sender: $sender, ')
          ..write('smsBody: $smsBody, ')
          ..write('smsTimestampMs: $smsTimestampMs, ')
          ..write('categoryUser: $categoryUser, ')
          ..write('notes: $notes, ')
          ..write('tags: $tags, ')
          ..write('excluded: $excluded, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmsLogTable extends SmsLog with TableInfo<$SmsLogTable, SmsLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _smsKeyMeta = const VerificationMeta('smsKey');
  @override
  late final GeneratedColumn<String> smsKey = GeneratedColumn<String>(
    'sms_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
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
  static const VerificationMeta _timestampMsMeta = const VerificationMeta(
    'timestampMs',
  );
  @override
  late final GeneratedColumn<int> timestampMs = GeneratedColumn<int>(
    'timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _txnIdMeta = const VerificationMeta('txnId');
  @override
  late final GeneratedColumn<String> txnId = GeneratedColumn<String>(
    'txn_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _processedAtMeta = const VerificationMeta(
    'processedAt',
  );
  @override
  late final GeneratedColumn<int> processedAt = GeneratedColumn<int>(
    'processed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('inbox'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    smsKey,
    sender,
    body,
    timestampMs,
    status,
    reason,
    txnId,
    processedAt,
    origin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sms_key')) {
      context.handle(
        _smsKeyMeta,
        smsKey.isAcceptableOrUnknown(data['sms_key']!, _smsKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_smsKeyMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('timestamp_ms')) {
      context.handle(
        _timestampMsMeta,
        timestampMs.isAcceptableOrUnknown(
          data['timestamp_ms']!,
          _timestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampMsMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('txn_id')) {
      context.handle(
        _txnIdMeta,
        txnId.isAcceptableOrUnknown(data['txn_id']!, _txnIdMeta),
      );
    }
    if (data.containsKey('processed_at')) {
      context.handle(
        _processedAtMeta,
        processedAt.isAcceptableOrUnknown(
          data['processed_at']!,
          _processedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_processedAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {smsKey};
  @override
  SmsLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsLogRow(
      smsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_key'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      timestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_ms'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      txnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}txn_id'],
      ),
      processedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}processed_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
    );
  }

  @override
  $SmsLogTable createAlias(String alias) {
    return $SmsLogTable(attachedDatabase, alias);
  }
}

class SmsLogRow extends DataClass implements Insertable<SmsLogRow> {
  final String smsKey;
  final String sender;
  final String body;
  final int timestampMs;

  /// txn | duplicate | rejected | bill | balance | error
  final String status;

  /// Rejection reason (wire name) or duplicate reason.
  final String? reason;

  /// The transaction this SMS produced, or the kept transaction it duplicated.
  final String? txnId;
  final int processedAt;

  /// inbox | live. A live SMS carries the SMS-centre time, the inbox copy the receive time, so the same SMS
  /// gets two keys; ingestion pairs them up ("echo") so it is never counted twice.
  final String origin;
  const SmsLogRow({
    required this.smsKey,
    required this.sender,
    required this.body,
    required this.timestampMs,
    required this.status,
    this.reason,
    this.txnId,
    required this.processedAt,
    required this.origin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sms_key'] = Variable<String>(smsKey);
    map['sender'] = Variable<String>(sender);
    map['body'] = Variable<String>(body);
    map['timestamp_ms'] = Variable<int>(timestampMs);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || txnId != null) {
      map['txn_id'] = Variable<String>(txnId);
    }
    map['processed_at'] = Variable<int>(processedAt);
    map['origin'] = Variable<String>(origin);
    return map;
  }

  SmsLogCompanion toCompanion(bool nullToAbsent) {
    return SmsLogCompanion(
      smsKey: Value(smsKey),
      sender: Value(sender),
      body: Value(body),
      timestampMs: Value(timestampMs),
      status: Value(status),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      txnId: txnId == null && nullToAbsent
          ? const Value.absent()
          : Value(txnId),
      processedAt: Value(processedAt),
      origin: Value(origin),
    );
  }

  factory SmsLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsLogRow(
      smsKey: serializer.fromJson<String>(json['smsKey']),
      sender: serializer.fromJson<String>(json['sender']),
      body: serializer.fromJson<String>(json['body']),
      timestampMs: serializer.fromJson<int>(json['timestampMs']),
      status: serializer.fromJson<String>(json['status']),
      reason: serializer.fromJson<String?>(json['reason']),
      txnId: serializer.fromJson<String?>(json['txnId']),
      processedAt: serializer.fromJson<int>(json['processedAt']),
      origin: serializer.fromJson<String>(json['origin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'smsKey': serializer.toJson<String>(smsKey),
      'sender': serializer.toJson<String>(sender),
      'body': serializer.toJson<String>(body),
      'timestampMs': serializer.toJson<int>(timestampMs),
      'status': serializer.toJson<String>(status),
      'reason': serializer.toJson<String?>(reason),
      'txnId': serializer.toJson<String?>(txnId),
      'processedAt': serializer.toJson<int>(processedAt),
      'origin': serializer.toJson<String>(origin),
    };
  }

  SmsLogRow copyWith({
    String? smsKey,
    String? sender,
    String? body,
    int? timestampMs,
    String? status,
    Value<String?> reason = const Value.absent(),
    Value<String?> txnId = const Value.absent(),
    int? processedAt,
    String? origin,
  }) => SmsLogRow(
    smsKey: smsKey ?? this.smsKey,
    sender: sender ?? this.sender,
    body: body ?? this.body,
    timestampMs: timestampMs ?? this.timestampMs,
    status: status ?? this.status,
    reason: reason.present ? reason.value : this.reason,
    txnId: txnId.present ? txnId.value : this.txnId,
    processedAt: processedAt ?? this.processedAt,
    origin: origin ?? this.origin,
  );
  SmsLogRow copyWithCompanion(SmsLogCompanion data) {
    return SmsLogRow(
      smsKey: data.smsKey.present ? data.smsKey.value : this.smsKey,
      sender: data.sender.present ? data.sender.value : this.sender,
      body: data.body.present ? data.body.value : this.body,
      timestampMs: data.timestampMs.present
          ? data.timestampMs.value
          : this.timestampMs,
      status: data.status.present ? data.status.value : this.status,
      reason: data.reason.present ? data.reason.value : this.reason,
      txnId: data.txnId.present ? data.txnId.value : this.txnId,
      processedAt: data.processedAt.present
          ? data.processedAt.value
          : this.processedAt,
      origin: data.origin.present ? data.origin.value : this.origin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsLogRow(')
          ..write('smsKey: $smsKey, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('txnId: $txnId, ')
          ..write('processedAt: $processedAt, ')
          ..write('origin: $origin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    smsKey,
    sender,
    body,
    timestampMs,
    status,
    reason,
    txnId,
    processedAt,
    origin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsLogRow &&
          other.smsKey == this.smsKey &&
          other.sender == this.sender &&
          other.body == this.body &&
          other.timestampMs == this.timestampMs &&
          other.status == this.status &&
          other.reason == this.reason &&
          other.txnId == this.txnId &&
          other.processedAt == this.processedAt &&
          other.origin == this.origin);
}

class SmsLogCompanion extends UpdateCompanion<SmsLogRow> {
  final Value<String> smsKey;
  final Value<String> sender;
  final Value<String> body;
  final Value<int> timestampMs;
  final Value<String> status;
  final Value<String?> reason;
  final Value<String?> txnId;
  final Value<int> processedAt;
  final Value<String> origin;
  final Value<int> rowid;
  const SmsLogCompanion({
    this.smsKey = const Value.absent(),
    this.sender = const Value.absent(),
    this.body = const Value.absent(),
    this.timestampMs = const Value.absent(),
    this.status = const Value.absent(),
    this.reason = const Value.absent(),
    this.txnId = const Value.absent(),
    this.processedAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsLogCompanion.insert({
    required String smsKey,
    required String sender,
    required String body,
    required int timestampMs,
    required String status,
    this.reason = const Value.absent(),
    this.txnId = const Value.absent(),
    required int processedAt,
    this.origin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : smsKey = Value(smsKey),
       sender = Value(sender),
       body = Value(body),
       timestampMs = Value(timestampMs),
       status = Value(status),
       processedAt = Value(processedAt);
  static Insertable<SmsLogRow> custom({
    Expression<String>? smsKey,
    Expression<String>? sender,
    Expression<String>? body,
    Expression<int>? timestampMs,
    Expression<String>? status,
    Expression<String>? reason,
    Expression<String>? txnId,
    Expression<int>? processedAt,
    Expression<String>? origin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (smsKey != null) 'sms_key': smsKey,
      if (sender != null) 'sender': sender,
      if (body != null) 'body': body,
      if (timestampMs != null) 'timestamp_ms': timestampMs,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
      if (txnId != null) 'txn_id': txnId,
      if (processedAt != null) 'processed_at': processedAt,
      if (origin != null) 'origin': origin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsLogCompanion copyWith({
    Value<String>? smsKey,
    Value<String>? sender,
    Value<String>? body,
    Value<int>? timestampMs,
    Value<String>? status,
    Value<String?>? reason,
    Value<String?>? txnId,
    Value<int>? processedAt,
    Value<String>? origin,
    Value<int>? rowid,
  }) {
    return SmsLogCompanion(
      smsKey: smsKey ?? this.smsKey,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      timestampMs: timestampMs ?? this.timestampMs,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      txnId: txnId ?? this.txnId,
      processedAt: processedAt ?? this.processedAt,
      origin: origin ?? this.origin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (smsKey.present) {
      map['sms_key'] = Variable<String>(smsKey.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (timestampMs.present) {
      map['timestamp_ms'] = Variable<int>(timestampMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (txnId.present) {
      map['txn_id'] = Variable<String>(txnId.value);
    }
    if (processedAt.present) {
      map['processed_at'] = Variable<int>(processedAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SmsLogCompanion(')
          ..write('smsKey: $smsKey, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('timestampMs: $timestampMs, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('txnId: $txnId, ')
          ..write('processedAt: $processedAt, ')
          ..write('origin: $origin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountLast4Meta = const VerificationMeta(
    'accountLast4',
  );
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
    'account_last4',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('savings'),
  );
  static const VerificationMeta _latestBalanceMinorMeta =
      const VerificationMeta('latestBalanceMinor');
  @override
  late final GeneratedColumn<int> latestBalanceMinor = GeneratedColumn<int>(
    'latest_balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestAvailableMinorMeta =
      const VerificationMeta('latestAvailableMinor');
  @override
  late final GeneratedColumn<int> latestAvailableMinor = GeneratedColumn<int>(
    'latest_available_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestCreditLimitMinorMeta =
      const VerificationMeta('latestCreditLimitMinor');
  @override
  late final GeneratedColumn<int> latestCreditLimitMinor = GeneratedColumn<int>(
    'latest_credit_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceAsOfMeta = const VerificationMeta(
    'balanceAsOf',
  );
  @override
  late final GeneratedColumn<String> balanceAsOf = GeneratedColumn<String>(
    'balance_as_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bank,
    accountLast4,
    displayName,
    kind,
    latestBalanceMinor,
    latestAvailableMinor,
    latestCreditLimitMinor,
    balanceAsOf,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    } else if (isInserting) {
      context.missing(_bankMeta);
    }
    if (data.containsKey('account_last4')) {
      context.handle(
        _accountLast4Meta,
        accountLast4.isAcceptableOrUnknown(
          data['account_last4']!,
          _accountLast4Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountLast4Meta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('latest_balance_minor')) {
      context.handle(
        _latestBalanceMinorMeta,
        latestBalanceMinor.isAcceptableOrUnknown(
          data['latest_balance_minor']!,
          _latestBalanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('latest_available_minor')) {
      context.handle(
        _latestAvailableMinorMeta,
        latestAvailableMinor.isAcceptableOrUnknown(
          data['latest_available_minor']!,
          _latestAvailableMinorMeta,
        ),
      );
    }
    if (data.containsKey('latest_credit_limit_minor')) {
      context.handle(
        _latestCreditLimitMinorMeta,
        latestCreditLimitMinor.isAcceptableOrUnknown(
          data['latest_credit_limit_minor']!,
          _latestCreditLimitMinorMeta,
        ),
      );
    }
    if (data.containsKey('balance_as_of')) {
      context.handle(
        _balanceAsOfMeta,
        balanceAsOf.isAcceptableOrUnknown(
          data['balance_as_of']!,
          _balanceAsOfMeta,
        ),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bank, accountLast4},
  ];
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      accountLast4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_last4'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      latestBalanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latest_balance_minor'],
      ),
      latestAvailableMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latest_available_minor'],
      ),
      latestCreditLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latest_credit_limit_minor'],
      ),
      balanceAsOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balance_as_of'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final int id;
  final String bank;
  final String accountLast4;
  final String? displayName;

  /// savings | card | wallet | cash
  final String kind;
  final int? latestBalanceMinor;
  final int? latestAvailableMinor;
  final int? latestCreditLimitMinor;
  final String? balanceAsOf;
  final bool hidden;
  const AccountRow({
    required this.id,
    required this.bank,
    required this.accountLast4,
    this.displayName,
    required this.kind,
    this.latestBalanceMinor,
    this.latestAvailableMinor,
    this.latestCreditLimitMinor,
    this.balanceAsOf,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank'] = Variable<String>(bank);
    map['account_last4'] = Variable<String>(accountLast4);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || latestBalanceMinor != null) {
      map['latest_balance_minor'] = Variable<int>(latestBalanceMinor);
    }
    if (!nullToAbsent || latestAvailableMinor != null) {
      map['latest_available_minor'] = Variable<int>(latestAvailableMinor);
    }
    if (!nullToAbsent || latestCreditLimitMinor != null) {
      map['latest_credit_limit_minor'] = Variable<int>(latestCreditLimitMinor);
    }
    if (!nullToAbsent || balanceAsOf != null) {
      map['balance_as_of'] = Variable<String>(balanceAsOf);
    }
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      bank: Value(bank),
      accountLast4: Value(accountLast4),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      kind: Value(kind),
      latestBalanceMinor: latestBalanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(latestBalanceMinor),
      latestAvailableMinor: latestAvailableMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(latestAvailableMinor),
      latestCreditLimitMinor: latestCreditLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(latestCreditLimitMinor),
      balanceAsOf: balanceAsOf == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceAsOf),
      hidden: Value(hidden),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<int>(json['id']),
      bank: serializer.fromJson<String>(json['bank']),
      accountLast4: serializer.fromJson<String>(json['accountLast4']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      kind: serializer.fromJson<String>(json['kind']),
      latestBalanceMinor: serializer.fromJson<int?>(json['latestBalanceMinor']),
      latestAvailableMinor: serializer.fromJson<int?>(
        json['latestAvailableMinor'],
      ),
      latestCreditLimitMinor: serializer.fromJson<int?>(
        json['latestCreditLimitMinor'],
      ),
      balanceAsOf: serializer.fromJson<String?>(json['balanceAsOf']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bank': serializer.toJson<String>(bank),
      'accountLast4': serializer.toJson<String>(accountLast4),
      'displayName': serializer.toJson<String?>(displayName),
      'kind': serializer.toJson<String>(kind),
      'latestBalanceMinor': serializer.toJson<int?>(latestBalanceMinor),
      'latestAvailableMinor': serializer.toJson<int?>(latestAvailableMinor),
      'latestCreditLimitMinor': serializer.toJson<int?>(latestCreditLimitMinor),
      'balanceAsOf': serializer.toJson<String?>(balanceAsOf),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  AccountRow copyWith({
    int? id,
    String? bank,
    String? accountLast4,
    Value<String?> displayName = const Value.absent(),
    String? kind,
    Value<int?> latestBalanceMinor = const Value.absent(),
    Value<int?> latestAvailableMinor = const Value.absent(),
    Value<int?> latestCreditLimitMinor = const Value.absent(),
    Value<String?> balanceAsOf = const Value.absent(),
    bool? hidden,
  }) => AccountRow(
    id: id ?? this.id,
    bank: bank ?? this.bank,
    accountLast4: accountLast4 ?? this.accountLast4,
    displayName: displayName.present ? displayName.value : this.displayName,
    kind: kind ?? this.kind,
    latestBalanceMinor: latestBalanceMinor.present
        ? latestBalanceMinor.value
        : this.latestBalanceMinor,
    latestAvailableMinor: latestAvailableMinor.present
        ? latestAvailableMinor.value
        : this.latestAvailableMinor,
    latestCreditLimitMinor: latestCreditLimitMinor.present
        ? latestCreditLimitMinor.value
        : this.latestCreditLimitMinor,
    balanceAsOf: balanceAsOf.present ? balanceAsOf.value : this.balanceAsOf,
    hidden: hidden ?? this.hidden,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      bank: data.bank.present ? data.bank.value : this.bank,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      kind: data.kind.present ? data.kind.value : this.kind,
      latestBalanceMinor: data.latestBalanceMinor.present
          ? data.latestBalanceMinor.value
          : this.latestBalanceMinor,
      latestAvailableMinor: data.latestAvailableMinor.present
          ? data.latestAvailableMinor.value
          : this.latestAvailableMinor,
      latestCreditLimitMinor: data.latestCreditLimitMinor.present
          ? data.latestCreditLimitMinor.value
          : this.latestCreditLimitMinor,
      balanceAsOf: data.balanceAsOf.present
          ? data.balanceAsOf.value
          : this.balanceAsOf,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('displayName: $displayName, ')
          ..write('kind: $kind, ')
          ..write('latestBalanceMinor: $latestBalanceMinor, ')
          ..write('latestAvailableMinor: $latestAvailableMinor, ')
          ..write('latestCreditLimitMinor: $latestCreditLimitMinor, ')
          ..write('balanceAsOf: $balanceAsOf, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bank,
    accountLast4,
    displayName,
    kind,
    latestBalanceMinor,
    latestAvailableMinor,
    latestCreditLimitMinor,
    balanceAsOf,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.bank == this.bank &&
          other.accountLast4 == this.accountLast4 &&
          other.displayName == this.displayName &&
          other.kind == this.kind &&
          other.latestBalanceMinor == this.latestBalanceMinor &&
          other.latestAvailableMinor == this.latestAvailableMinor &&
          other.latestCreditLimitMinor == this.latestCreditLimitMinor &&
          other.balanceAsOf == this.balanceAsOf &&
          other.hidden == this.hidden);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<int> id;
  final Value<String> bank;
  final Value<String> accountLast4;
  final Value<String?> displayName;
  final Value<String> kind;
  final Value<int?> latestBalanceMinor;
  final Value<int?> latestAvailableMinor;
  final Value<int?> latestCreditLimitMinor;
  final Value<String?> balanceAsOf;
  final Value<bool> hidden;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.displayName = const Value.absent(),
    this.kind = const Value.absent(),
    this.latestBalanceMinor = const Value.absent(),
    this.latestAvailableMinor = const Value.absent(),
    this.latestCreditLimitMinor = const Value.absent(),
    this.balanceAsOf = const Value.absent(),
    this.hidden = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String bank,
    required String accountLast4,
    this.displayName = const Value.absent(),
    this.kind = const Value.absent(),
    this.latestBalanceMinor = const Value.absent(),
    this.latestAvailableMinor = const Value.absent(),
    this.latestCreditLimitMinor = const Value.absent(),
    this.balanceAsOf = const Value.absent(),
    this.hidden = const Value.absent(),
  }) : bank = Value(bank),
       accountLast4 = Value(accountLast4);
  static Insertable<AccountRow> custom({
    Expression<int>? id,
    Expression<String>? bank,
    Expression<String>? accountLast4,
    Expression<String>? displayName,
    Expression<String>? kind,
    Expression<int>? latestBalanceMinor,
    Expression<int>? latestAvailableMinor,
    Expression<int>? latestCreditLimitMinor,
    Expression<String>? balanceAsOf,
    Expression<bool>? hidden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bank != null) 'bank': bank,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (displayName != null) 'display_name': displayName,
      if (kind != null) 'kind': kind,
      if (latestBalanceMinor != null)
        'latest_balance_minor': latestBalanceMinor,
      if (latestAvailableMinor != null)
        'latest_available_minor': latestAvailableMinor,
      if (latestCreditLimitMinor != null)
        'latest_credit_limit_minor': latestCreditLimitMinor,
      if (balanceAsOf != null) 'balance_as_of': balanceAsOf,
      if (hidden != null) 'hidden': hidden,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? bank,
    Value<String>? accountLast4,
    Value<String?>? displayName,
    Value<String>? kind,
    Value<int?>? latestBalanceMinor,
    Value<int?>? latestAvailableMinor,
    Value<int?>? latestCreditLimitMinor,
    Value<String?>? balanceAsOf,
    Value<bool>? hidden,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      bank: bank ?? this.bank,
      accountLast4: accountLast4 ?? this.accountLast4,
      displayName: displayName ?? this.displayName,
      kind: kind ?? this.kind,
      latestBalanceMinor: latestBalanceMinor ?? this.latestBalanceMinor,
      latestAvailableMinor: latestAvailableMinor ?? this.latestAvailableMinor,
      latestCreditLimitMinor:
          latestCreditLimitMinor ?? this.latestCreditLimitMinor,
      balanceAsOf: balanceAsOf ?? this.balanceAsOf,
      hidden: hidden ?? this.hidden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (latestBalanceMinor.present) {
      map['latest_balance_minor'] = Variable<int>(latestBalanceMinor.value);
    }
    if (latestAvailableMinor.present) {
      map['latest_available_minor'] = Variable<int>(latestAvailableMinor.value);
    }
    if (latestCreditLimitMinor.present) {
      map['latest_credit_limit_minor'] = Variable<int>(
        latestCreditLimitMinor.value,
      );
    }
    if (balanceAsOf.present) {
      map['balance_as_of'] = Variable<String>(balanceAsOf.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('displayName: $displayName, ')
          ..write('kind: $kind, ')
          ..write('latestBalanceMinor: $latestBalanceMinor, ')
          ..write('latestAvailableMinor: $latestAvailableMinor, ')
          ..write('latestCreditLimitMinor: $latestCreditLimitMinor, ')
          ..write('balanceAsOf: $balanceAsOf, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }
}

class $BalanceSnapshotsTable extends BalanceSnapshots
    with TableInfo<$BalanceSnapshotsTable, BalanceSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BalanceSnapshotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountLast4Meta = const VerificationMeta(
    'accountLast4',
  );
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
    'account_last4',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _asOfMeta = const VerificationMeta('asOf');
  @override
  late final GeneratedColumn<String> asOf = GeneratedColumn<String>(
    'as_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableMinorMeta = const VerificationMeta(
    'availableMinor',
  );
  @override
  late final GeneratedColumn<int> availableMinor = GeneratedColumn<int>(
    'available_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditLimitMinorMeta = const VerificationMeta(
    'creditLimitMinor',
  );
  @override
  late final GeneratedColumn<int> creditLimitMinor = GeneratedColumn<int>(
    'credit_limit_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _txnIdMeta = const VerificationMeta('txnId');
  @override
  late final GeneratedColumn<String> txnId = GeneratedColumn<String>(
    'txn_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smsKeyMeta = const VerificationMeta('smsKey');
  @override
  late final GeneratedColumn<String> smsKey = GeneratedColumn<String>(
    'sms_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bank,
    accountLast4,
    asOf,
    balanceMinor,
    availableMinor,
    creditLimitMinor,
    source,
    txnId,
    smsKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balance_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<BalanceSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    } else if (isInserting) {
      context.missing(_bankMeta);
    }
    if (data.containsKey('account_last4')) {
      context.handle(
        _accountLast4Meta,
        accountLast4.isAcceptableOrUnknown(
          data['account_last4']!,
          _accountLast4Meta,
        ),
      );
    }
    if (data.containsKey('as_of')) {
      context.handle(
        _asOfMeta,
        asOf.isAcceptableOrUnknown(data['as_of']!, _asOfMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('available_minor')) {
      context.handle(
        _availableMinorMeta,
        availableMinor.isAcceptableOrUnknown(
          data['available_minor']!,
          _availableMinorMeta,
        ),
      );
    }
    if (data.containsKey('credit_limit_minor')) {
      context.handle(
        _creditLimitMinorMeta,
        creditLimitMinor.isAcceptableOrUnknown(
          data['credit_limit_minor']!,
          _creditLimitMinorMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('txn_id')) {
      context.handle(
        _txnIdMeta,
        txnId.isAcceptableOrUnknown(data['txn_id']!, _txnIdMeta),
      );
    }
    if (data.containsKey('sms_key')) {
      context.handle(
        _smsKeyMeta,
        smsKey.isAcceptableOrUnknown(data['sms_key']!, _smsKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {smsKey},
  ];
  @override
  BalanceSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      accountLast4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_last4'],
      ),
      asOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}as_of'],
      ),
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      ),
      availableMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available_minor'],
      ),
      creditLimitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_minor'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      txnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}txn_id'],
      ),
      smsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_key'],
      ),
    );
  }

  @override
  $BalanceSnapshotsTable createAlias(String alias) {
    return $BalanceSnapshotsTable(attachedDatabase, alias);
  }
}

class BalanceSnapshotRow extends DataClass
    implements Insertable<BalanceSnapshotRow> {
  final int id;
  final String bank;
  final String? accountLast4;
  final String? asOf;
  final int? balanceMinor;
  final int? availableMinor;
  final int? creditLimitMinor;

  /// transaction | balance_sms
  final String source;
  final String? txnId;
  final String? smsKey;
  const BalanceSnapshotRow({
    required this.id,
    required this.bank,
    this.accountLast4,
    this.asOf,
    this.balanceMinor,
    this.availableMinor,
    this.creditLimitMinor,
    required this.source,
    this.txnId,
    this.smsKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank'] = Variable<String>(bank);
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    if (!nullToAbsent || asOf != null) {
      map['as_of'] = Variable<String>(asOf);
    }
    if (!nullToAbsent || balanceMinor != null) {
      map['balance_minor'] = Variable<int>(balanceMinor);
    }
    if (!nullToAbsent || availableMinor != null) {
      map['available_minor'] = Variable<int>(availableMinor);
    }
    if (!nullToAbsent || creditLimitMinor != null) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || txnId != null) {
      map['txn_id'] = Variable<String>(txnId);
    }
    if (!nullToAbsent || smsKey != null) {
      map['sms_key'] = Variable<String>(smsKey);
    }
    return map;
  }

  BalanceSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return BalanceSnapshotsCompanion(
      id: Value(id),
      bank: Value(bank),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      asOf: asOf == null && nullToAbsent ? const Value.absent() : Value(asOf),
      balanceMinor: balanceMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceMinor),
      availableMinor: availableMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(availableMinor),
      creditLimitMinor: creditLimitMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitMinor),
      source: Value(source),
      txnId: txnId == null && nullToAbsent
          ? const Value.absent()
          : Value(txnId),
      smsKey: smsKey == null && nullToAbsent
          ? const Value.absent()
          : Value(smsKey),
    );
  }

  factory BalanceSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceSnapshotRow(
      id: serializer.fromJson<int>(json['id']),
      bank: serializer.fromJson<String>(json['bank']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      asOf: serializer.fromJson<String?>(json['asOf']),
      balanceMinor: serializer.fromJson<int?>(json['balanceMinor']),
      availableMinor: serializer.fromJson<int?>(json['availableMinor']),
      creditLimitMinor: serializer.fromJson<int?>(json['creditLimitMinor']),
      source: serializer.fromJson<String>(json['source']),
      txnId: serializer.fromJson<String?>(json['txnId']),
      smsKey: serializer.fromJson<String?>(json['smsKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bank': serializer.toJson<String>(bank),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'asOf': serializer.toJson<String?>(asOf),
      'balanceMinor': serializer.toJson<int?>(balanceMinor),
      'availableMinor': serializer.toJson<int?>(availableMinor),
      'creditLimitMinor': serializer.toJson<int?>(creditLimitMinor),
      'source': serializer.toJson<String>(source),
      'txnId': serializer.toJson<String?>(txnId),
      'smsKey': serializer.toJson<String?>(smsKey),
    };
  }

  BalanceSnapshotRow copyWith({
    int? id,
    String? bank,
    Value<String?> accountLast4 = const Value.absent(),
    Value<String?> asOf = const Value.absent(),
    Value<int?> balanceMinor = const Value.absent(),
    Value<int?> availableMinor = const Value.absent(),
    Value<int?> creditLimitMinor = const Value.absent(),
    String? source,
    Value<String?> txnId = const Value.absent(),
    Value<String?> smsKey = const Value.absent(),
  }) => BalanceSnapshotRow(
    id: id ?? this.id,
    bank: bank ?? this.bank,
    accountLast4: accountLast4.present ? accountLast4.value : this.accountLast4,
    asOf: asOf.present ? asOf.value : this.asOf,
    balanceMinor: balanceMinor.present ? balanceMinor.value : this.balanceMinor,
    availableMinor: availableMinor.present
        ? availableMinor.value
        : this.availableMinor,
    creditLimitMinor: creditLimitMinor.present
        ? creditLimitMinor.value
        : this.creditLimitMinor,
    source: source ?? this.source,
    txnId: txnId.present ? txnId.value : this.txnId,
    smsKey: smsKey.present ? smsKey.value : this.smsKey,
  );
  BalanceSnapshotRow copyWithCompanion(BalanceSnapshotsCompanion data) {
    return BalanceSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      bank: data.bank.present ? data.bank.value : this.bank,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      asOf: data.asOf.present ? data.asOf.value : this.asOf,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      availableMinor: data.availableMinor.present
          ? data.availableMinor.value
          : this.availableMinor,
      creditLimitMinor: data.creditLimitMinor.present
          ? data.creditLimitMinor.value
          : this.creditLimitMinor,
      source: data.source.present ? data.source.value : this.source,
      txnId: data.txnId.present ? data.txnId.value : this.txnId,
      smsKey: data.smsKey.present ? data.smsKey.value : this.smsKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceSnapshotRow(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('asOf: $asOf, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('source: $source, ')
          ..write('txnId: $txnId, ')
          ..write('smsKey: $smsKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bank,
    accountLast4,
    asOf,
    balanceMinor,
    availableMinor,
    creditLimitMinor,
    source,
    txnId,
    smsKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceSnapshotRow &&
          other.id == this.id &&
          other.bank == this.bank &&
          other.accountLast4 == this.accountLast4 &&
          other.asOf == this.asOf &&
          other.balanceMinor == this.balanceMinor &&
          other.availableMinor == this.availableMinor &&
          other.creditLimitMinor == this.creditLimitMinor &&
          other.source == this.source &&
          other.txnId == this.txnId &&
          other.smsKey == this.smsKey);
}

class BalanceSnapshotsCompanion extends UpdateCompanion<BalanceSnapshotRow> {
  final Value<int> id;
  final Value<String> bank;
  final Value<String?> accountLast4;
  final Value<String?> asOf;
  final Value<int?> balanceMinor;
  final Value<int?> availableMinor;
  final Value<int?> creditLimitMinor;
  final Value<String> source;
  final Value<String?> txnId;
  final Value<String?> smsKey;
  const BalanceSnapshotsCompanion({
    this.id = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.asOf = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    this.source = const Value.absent(),
    this.txnId = const Value.absent(),
    this.smsKey = const Value.absent(),
  });
  BalanceSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required String bank,
    this.accountLast4 = const Value.absent(),
    this.asOf = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.creditLimitMinor = const Value.absent(),
    required String source,
    this.txnId = const Value.absent(),
    this.smsKey = const Value.absent(),
  }) : bank = Value(bank),
       source = Value(source);
  static Insertable<BalanceSnapshotRow> custom({
    Expression<int>? id,
    Expression<String>? bank,
    Expression<String>? accountLast4,
    Expression<String>? asOf,
    Expression<int>? balanceMinor,
    Expression<int>? availableMinor,
    Expression<int>? creditLimitMinor,
    Expression<String>? source,
    Expression<String>? txnId,
    Expression<String>? smsKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bank != null) 'bank': bank,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (asOf != null) 'as_of': asOf,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (availableMinor != null) 'available_minor': availableMinor,
      if (creditLimitMinor != null) 'credit_limit_minor': creditLimitMinor,
      if (source != null) 'source': source,
      if (txnId != null) 'txn_id': txnId,
      if (smsKey != null) 'sms_key': smsKey,
    });
  }

  BalanceSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<String>? bank,
    Value<String?>? accountLast4,
    Value<String?>? asOf,
    Value<int?>? balanceMinor,
    Value<int?>? availableMinor,
    Value<int?>? creditLimitMinor,
    Value<String>? source,
    Value<String?>? txnId,
    Value<String?>? smsKey,
  }) {
    return BalanceSnapshotsCompanion(
      id: id ?? this.id,
      bank: bank ?? this.bank,
      accountLast4: accountLast4 ?? this.accountLast4,
      asOf: asOf ?? this.asOf,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      availableMinor: availableMinor ?? this.availableMinor,
      creditLimitMinor: creditLimitMinor ?? this.creditLimitMinor,
      source: source ?? this.source,
      txnId: txnId ?? this.txnId,
      smsKey: smsKey ?? this.smsKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (asOf.present) {
      map['as_of'] = Variable<String>(asOf.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (availableMinor.present) {
      map['available_minor'] = Variable<int>(availableMinor.value);
    }
    if (creditLimitMinor.present) {
      map['credit_limit_minor'] = Variable<int>(creditLimitMinor.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (txnId.present) {
      map['txn_id'] = Variable<String>(txnId.value);
    }
    if (smsKey.present) {
      map['sms_key'] = Variable<String>(smsKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('asOf: $asOf, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('creditLimitMinor: $creditLimitMinor, ')
          ..write('source: $source, ')
          ..write('txnId: $txnId, ')
          ..write('smsKey: $smsKey')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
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
  static const VerificationMeta _billerMeta = const VerificationMeta('biller');
  @override
  late final GeneratedColumn<String> biller = GeneratedColumn<String>(
    'biller',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountDueMinorMeta = const VerificationMeta(
    'amountDueMinor',
  );
  @override
  late final GeneratedColumn<int> amountDueMinor = GeneratedColumn<int>(
    'amount_due_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minDueMinorMeta = const VerificationMeta(
    'minDueMinor',
  );
  @override
  late final GeneratedColumn<int> minDueMinor = GeneratedColumn<int>(
    'min_due_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountLast4Meta = const VerificationMeta(
    'accountLast4',
  );
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
    'account_last4',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('due'),
  );
  static const VerificationMeta _smsKeyMeta = const VerificationMeta('smsKey');
  @override
  late final GeneratedColumn<String> smsKey = GeneratedColumn<String>(
    'sms_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    billId,
    kind,
    biller,
    amountDueMinor,
    minDueMinor,
    dueDate,
    accountLast4,
    status,
    smsKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('biller')) {
      context.handle(
        _billerMeta,
        biller.isAcceptableOrUnknown(data['biller']!, _billerMeta),
      );
    } else if (isInserting) {
      context.missing(_billerMeta);
    }
    if (data.containsKey('amount_due_minor')) {
      context.handle(
        _amountDueMinorMeta,
        amountDueMinor.isAcceptableOrUnknown(
          data['amount_due_minor']!,
          _amountDueMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountDueMinorMeta);
    }
    if (data.containsKey('min_due_minor')) {
      context.handle(
        _minDueMinorMeta,
        minDueMinor.isAcceptableOrUnknown(
          data['min_due_minor']!,
          _minDueMinorMeta,
        ),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('account_last4')) {
      context.handle(
        _accountLast4Meta,
        accountLast4.isAcceptableOrUnknown(
          data['account_last4']!,
          _accountLast4Meta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('sms_key')) {
      context.handle(
        _smsKeyMeta,
        smsKey.isAcceptableOrUnknown(data['sms_key']!, _smsKeyMeta),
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
  Set<GeneratedColumn> get $primaryKey => {billId};
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      biller: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}biller'],
      )!,
      amountDueMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_due_minor'],
      )!,
      minDueMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_due_minor'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      accountLast4: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_last4'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      smsKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
  final String billId;
  final String kind;
  final String biller;
  final int amountDueMinor;
  final int? minDueMinor;
  final String? dueDate;
  final String? accountLast4;

  /// due | paid | dismissed (user-owned once set)
  final String status;
  final String? smsKey;
  final int createdAt;
  const BillRow({
    required this.billId,
    required this.kind,
    required this.biller,
    required this.amountDueMinor,
    this.minDueMinor,
    this.dueDate,
    this.accountLast4,
    required this.status,
    this.smsKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bill_id'] = Variable<String>(billId);
    map['kind'] = Variable<String>(kind);
    map['biller'] = Variable<String>(biller);
    map['amount_due_minor'] = Variable<int>(amountDueMinor);
    if (!nullToAbsent || minDueMinor != null) {
      map['min_due_minor'] = Variable<int>(minDueMinor);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || smsKey != null) {
      map['sms_key'] = Variable<String>(smsKey);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      billId: Value(billId),
      kind: Value(kind),
      biller: Value(biller),
      amountDueMinor: Value(amountDueMinor),
      minDueMinor: minDueMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(minDueMinor),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      status: Value(status),
      smsKey: smsKey == null && nullToAbsent
          ? const Value.absent()
          : Value(smsKey),
      createdAt: Value(createdAt),
    );
  }

  factory BillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      billId: serializer.fromJson<String>(json['billId']),
      kind: serializer.fromJson<String>(json['kind']),
      biller: serializer.fromJson<String>(json['biller']),
      amountDueMinor: serializer.fromJson<int>(json['amountDueMinor']),
      minDueMinor: serializer.fromJson<int?>(json['minDueMinor']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      status: serializer.fromJson<String>(json['status']),
      smsKey: serializer.fromJson<String?>(json['smsKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'billId': serializer.toJson<String>(billId),
      'kind': serializer.toJson<String>(kind),
      'biller': serializer.toJson<String>(biller),
      'amountDueMinor': serializer.toJson<int>(amountDueMinor),
      'minDueMinor': serializer.toJson<int?>(minDueMinor),
      'dueDate': serializer.toJson<String?>(dueDate),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'status': serializer.toJson<String>(status),
      'smsKey': serializer.toJson<String?>(smsKey),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  BillRow copyWith({
    String? billId,
    String? kind,
    String? biller,
    int? amountDueMinor,
    Value<int?> minDueMinor = const Value.absent(),
    Value<String?> dueDate = const Value.absent(),
    Value<String?> accountLast4 = const Value.absent(),
    String? status,
    Value<String?> smsKey = const Value.absent(),
    int? createdAt,
  }) => BillRow(
    billId: billId ?? this.billId,
    kind: kind ?? this.kind,
    biller: biller ?? this.biller,
    amountDueMinor: amountDueMinor ?? this.amountDueMinor,
    minDueMinor: minDueMinor.present ? minDueMinor.value : this.minDueMinor,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    accountLast4: accountLast4.present ? accountLast4.value : this.accountLast4,
    status: status ?? this.status,
    smsKey: smsKey.present ? smsKey.value : this.smsKey,
    createdAt: createdAt ?? this.createdAt,
  );
  BillRow copyWithCompanion(BillsCompanion data) {
    return BillRow(
      billId: data.billId.present ? data.billId.value : this.billId,
      kind: data.kind.present ? data.kind.value : this.kind,
      biller: data.biller.present ? data.biller.value : this.biller,
      amountDueMinor: data.amountDueMinor.present
          ? data.amountDueMinor.value
          : this.amountDueMinor,
      minDueMinor: data.minDueMinor.present
          ? data.minDueMinor.value
          : this.minDueMinor,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      status: data.status.present ? data.status.value : this.status,
      smsKey: data.smsKey.present ? data.smsKey.value : this.smsKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('billId: $billId, ')
          ..write('kind: $kind, ')
          ..write('biller: $biller, ')
          ..write('amountDueMinor: $amountDueMinor, ')
          ..write('minDueMinor: $minDueMinor, ')
          ..write('dueDate: $dueDate, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('status: $status, ')
          ..write('smsKey: $smsKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    billId,
    kind,
    biller,
    amountDueMinor,
    minDueMinor,
    dueDate,
    accountLast4,
    status,
    smsKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.billId == this.billId &&
          other.kind == this.kind &&
          other.biller == this.biller &&
          other.amountDueMinor == this.amountDueMinor &&
          other.minDueMinor == this.minDueMinor &&
          other.dueDate == this.dueDate &&
          other.accountLast4 == this.accountLast4 &&
          other.status == this.status &&
          other.smsKey == this.smsKey &&
          other.createdAt == this.createdAt);
}

class BillsCompanion extends UpdateCompanion<BillRow> {
  final Value<String> billId;
  final Value<String> kind;
  final Value<String> biller;
  final Value<int> amountDueMinor;
  final Value<int?> minDueMinor;
  final Value<String?> dueDate;
  final Value<String?> accountLast4;
  final Value<String> status;
  final Value<String?> smsKey;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BillsCompanion({
    this.billId = const Value.absent(),
    this.kind = const Value.absent(),
    this.biller = const Value.absent(),
    this.amountDueMinor = const Value.absent(),
    this.minDueMinor = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.status = const Value.absent(),
    this.smsKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillsCompanion.insert({
    required String billId,
    required String kind,
    required String biller,
    required int amountDueMinor,
    this.minDueMinor = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.status = const Value.absent(),
    this.smsKey = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : billId = Value(billId),
       kind = Value(kind),
       biller = Value(biller),
       amountDueMinor = Value(amountDueMinor),
       createdAt = Value(createdAt);
  static Insertable<BillRow> custom({
    Expression<String>? billId,
    Expression<String>? kind,
    Expression<String>? biller,
    Expression<int>? amountDueMinor,
    Expression<int>? minDueMinor,
    Expression<String>? dueDate,
    Expression<String>? accountLast4,
    Expression<String>? status,
    Expression<String>? smsKey,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (billId != null) 'bill_id': billId,
      if (kind != null) 'kind': kind,
      if (biller != null) 'biller': biller,
      if (amountDueMinor != null) 'amount_due_minor': amountDueMinor,
      if (minDueMinor != null) 'min_due_minor': minDueMinor,
      if (dueDate != null) 'due_date': dueDate,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (status != null) 'status': status,
      if (smsKey != null) 'sms_key': smsKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillsCompanion copyWith({
    Value<String>? billId,
    Value<String>? kind,
    Value<String>? biller,
    Value<int>? amountDueMinor,
    Value<int?>? minDueMinor,
    Value<String?>? dueDate,
    Value<String?>? accountLast4,
    Value<String>? status,
    Value<String?>? smsKey,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return BillsCompanion(
      billId: billId ?? this.billId,
      kind: kind ?? this.kind,
      biller: biller ?? this.biller,
      amountDueMinor: amountDueMinor ?? this.amountDueMinor,
      minDueMinor: minDueMinor ?? this.minDueMinor,
      dueDate: dueDate ?? this.dueDate,
      accountLast4: accountLast4 ?? this.accountLast4,
      status: status ?? this.status,
      smsKey: smsKey ?? this.smsKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (biller.present) {
      map['biller'] = Variable<String>(biller.value);
    }
    if (amountDueMinor.present) {
      map['amount_due_minor'] = Variable<int>(amountDueMinor.value);
    }
    if (minDueMinor.present) {
      map['min_due_minor'] = Variable<int>(minDueMinor.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (smsKey.present) {
      map['sms_key'] = Variable<String>(smsKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('billId: $billId, ')
          ..write('kind: $kind, ')
          ..write('biller: $biller, ')
          ..write('amountDueMinor: $amountDueMinor, ')
          ..write('minDueMinor: $minDueMinor, ')
          ..write('dueDate: $dueDate, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('status: $status, ')
          ..write('smsKey: $smsKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantRulesTable extends MerchantRules
    with TableInfo<$MerchantRulesTable, MerchantRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _payeeKeyMeta = const VerificationMeta(
    'payeeKey',
  );
  @override
  late final GeneratedColumn<String> payeeKey = GeneratedColumn<String>(
    'payee_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [payeeKey, category, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('payee_key')) {
      context.handle(
        _payeeKeyMeta,
        payeeKey.isAcceptableOrUnknown(data['payee_key']!, _payeeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_payeeKeyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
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
  Set<GeneratedColumn> get $primaryKey => {payeeKey};
  @override
  MerchantRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantRuleRow(
      payeeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payee_key'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MerchantRulesTable createAlias(String alias) {
    return $MerchantRulesTable(attachedDatabase, alias);
  }
}

class MerchantRuleRow extends DataClass implements Insertable<MerchantRuleRow> {
  final String payeeKey;
  final String category;
  final int createdAt;
  const MerchantRuleRow({
    required this.payeeKey,
    required this.category,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['payee_key'] = Variable<String>(payeeKey);
    map['category'] = Variable<String>(category);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MerchantRulesCompanion toCompanion(bool nullToAbsent) {
    return MerchantRulesCompanion(
      payeeKey: Value(payeeKey),
      category: Value(category),
      createdAt: Value(createdAt),
    );
  }

  factory MerchantRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantRuleRow(
      payeeKey: serializer.fromJson<String>(json['payeeKey']),
      category: serializer.fromJson<String>(json['category']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'payeeKey': serializer.toJson<String>(payeeKey),
      'category': serializer.toJson<String>(category),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MerchantRuleRow copyWith({
    String? payeeKey,
    String? category,
    int? createdAt,
  }) => MerchantRuleRow(
    payeeKey: payeeKey ?? this.payeeKey,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );
  MerchantRuleRow copyWithCompanion(MerchantRulesCompanion data) {
    return MerchantRuleRow(
      payeeKey: data.payeeKey.present ? data.payeeKey.value : this.payeeKey,
      category: data.category.present ? data.category.value : this.category,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantRuleRow(')
          ..write('payeeKey: $payeeKey, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(payeeKey, category, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantRuleRow &&
          other.payeeKey == this.payeeKey &&
          other.category == this.category &&
          other.createdAt == this.createdAt);
}

class MerchantRulesCompanion extends UpdateCompanion<MerchantRuleRow> {
  final Value<String> payeeKey;
  final Value<String> category;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MerchantRulesCompanion({
    this.payeeKey = const Value.absent(),
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantRulesCompanion.insert({
    required String payeeKey,
    required String category,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : payeeKey = Value(payeeKey),
       category = Value(category),
       createdAt = Value(createdAt);
  static Insertable<MerchantRuleRow> custom({
    Expression<String>? payeeKey,
    Expression<String>? category,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (payeeKey != null) 'payee_key': payeeKey,
      if (category != null) 'category': category,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantRulesCompanion copyWith({
    Value<String>? payeeKey,
    Value<String>? category,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MerchantRulesCompanion(
      payeeKey: payeeKey ?? this.payeeKey,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (payeeKey.present) {
      map['payee_key'] = Variable<String>(payeeKey.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantRulesCompanion(')
          ..write('payeeKey: $payeeKey, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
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

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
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
  SettingRow copyWithCompanion(SettingsCompanion data) {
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

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KoinDatabase extends GeneratedDatabase {
  _$KoinDatabase(QueryExecutor e) : super(e);
  $KoinDatabaseManager get managers => $KoinDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $SmsLogTable smsLog = $SmsLogTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $BalanceSnapshotsTable balanceSnapshots = $BalanceSnapshotsTable(
    this,
  );
  late final $BillsTable bills = $BillsTable(this);
  late final $MerchantRulesTable merchantRules = $MerchantRulesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index idxTxnAt = Index(
    'idx_txn_at',
    'CREATE INDEX idx_txn_at ON transactions (txn_at)',
  );
  late final Index idxTxnDirectionAt = Index(
    'idx_txn_direction_at',
    'CREATE INDEX idx_txn_direction_at ON transactions (direction, txn_at)',
  );
  late final Index idxTxnCategory = Index(
    'idx_txn_category',
    'CREATE INDEX idx_txn_category ON transactions (category)',
  );
  late final Index idxTxnAccount = Index(
    'idx_txn_account',
    'CREATE INDEX idx_txn_account ON transactions (bank, account_last4)',
  );
  late final Index idxTxnPayeeKey = Index(
    'idx_txn_payee_key',
    'CREATE INDEX idx_txn_payee_key ON transactions (payee_key)',
  );
  late final Index idxSmsStatus = Index(
    'idx_sms_status',
    'CREATE INDEX idx_sms_status ON sms_log (status)',
  );
  late final Index idxBalanceAccount = Index(
    'idx_balance_account',
    'CREATE INDEX idx_balance_account ON balance_snapshots (bank, account_last4, as_of)',
  );
  late final Index idxBillDue = Index(
    'idx_bill_due',
    'CREATE INDEX idx_bill_due ON bills (due_date, status)',
  );
  late final TransactionsDao transactionsDao = TransactionsDao(
    this as KoinDatabase,
  );
  late final SmsLogDao smsLogDao = SmsLogDao(this as KoinDatabase);
  late final AccountsDao accountsDao = AccountsDao(this as KoinDatabase);
  late final BillsDao billsDao = BillsDao(this as KoinDatabase);
  late final MerchantRulesDao merchantRulesDao = MerchantRulesDao(
    this as KoinDatabase,
  );
  late final SettingsDao settingsDao = SettingsDao(this as KoinDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    smsLog,
    accounts,
    balanceSnapshots,
    bills,
    merchantRules,
    settings,
    idxTxnAt,
    idxTxnDirectionAt,
    idxTxnCategory,
    idxTxnAccount,
    idxTxnPayeeKey,
    idxSmsStatus,
    idxBalanceAccount,
    idxBillDue,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String txnId,
      Value<String?> smsKey,
      required String direction,
      required String type,
      required int amountMinor,
      Value<String> currency,
      required String bank,
      Value<String?> reportedBank,
      Value<String?> accountLast4,
      Value<String?> toAccount,
      Value<String?> payee,
      Value<String?> payeeKey,
      Value<String> payeeType,
      Value<String?> merchantRaw,
      Value<String?> vpa,
      Value<String?> reference,
      Value<bool> refPartial,
      Value<int?> balanceMinor,
      Value<int?> availableMinor,
      Value<int?> creditLimitMinor,
      Value<String?> channel,
      Value<bool> isFromCard,
      Value<String?> txnDate,
      required int txnAt,
      Value<String> dateSource,
      Value<String?> category,
      Value<double> confidence,
      Value<String?> template,
      required String sender,
      required String smsBody,
      Value<int> smsTimestampMs,
      Value<String?> categoryUser,
      Value<String?> notes,
      Value<String> tags,
      Value<bool> excluded,
      Value<double?> lat,
      Value<double?> lng,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> txnId,
      Value<String?> smsKey,
      Value<String> direction,
      Value<String> type,
      Value<int> amountMinor,
      Value<String> currency,
      Value<String> bank,
      Value<String?> reportedBank,
      Value<String?> accountLast4,
      Value<String?> toAccount,
      Value<String?> payee,
      Value<String?> payeeKey,
      Value<String> payeeType,
      Value<String?> merchantRaw,
      Value<String?> vpa,
      Value<String?> reference,
      Value<bool> refPartial,
      Value<int?> balanceMinor,
      Value<int?> availableMinor,
      Value<int?> creditLimitMinor,
      Value<String?> channel,
      Value<bool> isFromCard,
      Value<String?> txnDate,
      Value<int> txnAt,
      Value<String> dateSource,
      Value<String?> category,
      Value<double> confidence,
      Value<String?> template,
      Value<String> sender,
      Value<String> smsBody,
      Value<int> smsTimestampMs,
      Value<String?> categoryUser,
      Value<String?> notes,
      Value<String> tags,
      Value<bool> excluded,
      Value<double?> lat,
      Value<double?> lng,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$KoinDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedBank => $composableBuilder(
    column: $table.reportedBank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccount => $composableBuilder(
    column: $table.toAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payeeKey => $composableBuilder(
    column: $table.payeeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payeeType => $composableBuilder(
    column: $table.payeeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchantRaw => $composableBuilder(
    column: $table.merchantRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vpa => $composableBuilder(
    column: $table.vpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get refPartial => $composableBuilder(
    column: $table.refPartial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFromCard => $composableBuilder(
    column: $table.isFromCard,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txnDate => $composableBuilder(
    column: $table.txnDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get txnAt => $composableBuilder(
    column: $table.txnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsBody => $composableBuilder(
    column: $table.smsBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get smsTimestampMs => $composableBuilder(
    column: $table.smsTimestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryUser => $composableBuilder(
    column: $table.categoryUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$KoinDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedBank => $composableBuilder(
    column: $table.reportedBank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccount => $composableBuilder(
    column: $table.toAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payee => $composableBuilder(
    column: $table.payee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payeeKey => $composableBuilder(
    column: $table.payeeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payeeType => $composableBuilder(
    column: $table.payeeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchantRaw => $composableBuilder(
    column: $table.merchantRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vpa => $composableBuilder(
    column: $table.vpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get refPartial => $composableBuilder(
    column: $table.refPartial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFromCard => $composableBuilder(
    column: $table.isFromCard,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txnDate => $composableBuilder(
    column: $table.txnDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get txnAt => $composableBuilder(
    column: $table.txnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get template => $composableBuilder(
    column: $table.template,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsBody => $composableBuilder(
    column: $table.smsBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get smsTimestampMs => $composableBuilder(
    column: $table.smsTimestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryUser => $composableBuilder(
    column: $table.categoryUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$KoinDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get txnId =>
      $composableBuilder(column: $table.txnId, builder: (column) => column);

  GeneratedColumn<String> get smsKey =>
      $composableBuilder(column: $table.smsKey, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get reportedBank => $composableBuilder(
    column: $table.reportedBank,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toAccount =>
      $composableBuilder(column: $table.toAccount, builder: (column) => column);

  GeneratedColumn<String> get payee =>
      $composableBuilder(column: $table.payee, builder: (column) => column);

  GeneratedColumn<String> get payeeKey =>
      $composableBuilder(column: $table.payeeKey, builder: (column) => column);

  GeneratedColumn<String> get payeeType =>
      $composableBuilder(column: $table.payeeType, builder: (column) => column);

  GeneratedColumn<String> get merchantRaw => $composableBuilder(
    column: $table.merchantRaw,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vpa =>
      $composableBuilder(column: $table.vpa, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<bool> get refPartial => $composableBuilder(
    column: $table.refPartial,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<bool> get isFromCard => $composableBuilder(
    column: $table.isFromCard,
    builder: (column) => column,
  );

  GeneratedColumn<String> get txnDate =>
      $composableBuilder(column: $table.txnDate, builder: (column) => column);

  GeneratedColumn<int> get txnAt =>
      $composableBuilder(column: $table.txnAt, builder: (column) => column);

  GeneratedColumn<String> get dateSource => $composableBuilder(
    column: $table.dateSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get template =>
      $composableBuilder(column: $table.template, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get smsBody =>
      $composableBuilder(column: $table.smsBody, builder: (column) => column);

  GeneratedColumn<int> get smsTimestampMs => $composableBuilder(
    column: $table.smsTimestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryUser => $composableBuilder(
    column: $table.categoryUser,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<bool> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $TransactionsTable,
          TxnRow,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (TxnRow, BaseReferences<_$KoinDatabase, $TransactionsTable, TxnRow>),
          TxnRow,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$KoinDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> txnId = const Value.absent(),
                Value<String?> smsKey = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String?> reportedBank = const Value.absent(),
                Value<String?> accountLast4 = const Value.absent(),
                Value<String?> toAccount = const Value.absent(),
                Value<String?> payee = const Value.absent(),
                Value<String?> payeeKey = const Value.absent(),
                Value<String> payeeType = const Value.absent(),
                Value<String?> merchantRaw = const Value.absent(),
                Value<String?> vpa = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<bool> refPartial = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<String?> channel = const Value.absent(),
                Value<bool> isFromCard = const Value.absent(),
                Value<String?> txnDate = const Value.absent(),
                Value<int> txnAt = const Value.absent(),
                Value<String> dateSource = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> template = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> smsBody = const Value.absent(),
                Value<int> smsTimestampMs = const Value.absent(),
                Value<String?> categoryUser = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                txnId: txnId,
                smsKey: smsKey,
                direction: direction,
                type: type,
                amountMinor: amountMinor,
                currency: currency,
                bank: bank,
                reportedBank: reportedBank,
                accountLast4: accountLast4,
                toAccount: toAccount,
                payee: payee,
                payeeKey: payeeKey,
                payeeType: payeeType,
                merchantRaw: merchantRaw,
                vpa: vpa,
                reference: reference,
                refPartial: refPartial,
                balanceMinor: balanceMinor,
                availableMinor: availableMinor,
                creditLimitMinor: creditLimitMinor,
                channel: channel,
                isFromCard: isFromCard,
                txnDate: txnDate,
                txnAt: txnAt,
                dateSource: dateSource,
                category: category,
                confidence: confidence,
                template: template,
                sender: sender,
                smsBody: smsBody,
                smsTimestampMs: smsTimestampMs,
                categoryUser: categoryUser,
                notes: notes,
                tags: tags,
                excluded: excluded,
                lat: lat,
                lng: lng,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String txnId,
                Value<String?> smsKey = const Value.absent(),
                required String direction,
                required String type,
                required int amountMinor,
                Value<String> currency = const Value.absent(),
                required String bank,
                Value<String?> reportedBank = const Value.absent(),
                Value<String?> accountLast4 = const Value.absent(),
                Value<String?> toAccount = const Value.absent(),
                Value<String?> payee = const Value.absent(),
                Value<String?> payeeKey = const Value.absent(),
                Value<String> payeeType = const Value.absent(),
                Value<String?> merchantRaw = const Value.absent(),
                Value<String?> vpa = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<bool> refPartial = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<String?> channel = const Value.absent(),
                Value<bool> isFromCard = const Value.absent(),
                Value<String?> txnDate = const Value.absent(),
                required int txnAt,
                Value<String> dateSource = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> template = const Value.absent(),
                required String sender,
                required String smsBody,
                Value<int> smsTimestampMs = const Value.absent(),
                Value<String?> categoryUser = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                txnId: txnId,
                smsKey: smsKey,
                direction: direction,
                type: type,
                amountMinor: amountMinor,
                currency: currency,
                bank: bank,
                reportedBank: reportedBank,
                accountLast4: accountLast4,
                toAccount: toAccount,
                payee: payee,
                payeeKey: payeeKey,
                payeeType: payeeType,
                merchantRaw: merchantRaw,
                vpa: vpa,
                reference: reference,
                refPartial: refPartial,
                balanceMinor: balanceMinor,
                availableMinor: availableMinor,
                creditLimitMinor: creditLimitMinor,
                channel: channel,
                isFromCard: isFromCard,
                txnDate: txnDate,
                txnAt: txnAt,
                dateSource: dateSource,
                category: category,
                confidence: confidence,
                template: template,
                sender: sender,
                smsBody: smsBody,
                smsTimestampMs: smsTimestampMs,
                categoryUser: categoryUser,
                notes: notes,
                tags: tags,
                excluded: excluded,
                lat: lat,
                lng: lng,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, TxnRow>(table),
                  BaseReferences<_$KoinDatabase, $TransactionsTable, TxnRow>(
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

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $TransactionsTable,
      TxnRow,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (TxnRow, BaseReferences<_$KoinDatabase, $TransactionsTable, TxnRow>),
      TxnRow,
      PrefetchHooks Function()
    >;
typedef $$SmsLogTableCreateCompanionBuilder =
    SmsLogCompanion Function({
      required String smsKey,
      required String sender,
      required String body,
      required int timestampMs,
      required String status,
      Value<String?> reason,
      Value<String?> txnId,
      required int processedAt,
      Value<String> origin,
      Value<int> rowid,
    });
typedef $$SmsLogTableUpdateCompanionBuilder =
    SmsLogCompanion Function({
      Value<String> smsKey,
      Value<String> sender,
      Value<String> body,
      Value<int> timestampMs,
      Value<String> status,
      Value<String?> reason,
      Value<String?> txnId,
      Value<int> processedAt,
      Value<String> origin,
      Value<int> rowid,
    });

class $$SmsLogTableFilterComposer
    extends Composer<_$KoinDatabase, $SmsLogTable> {
  $$SmsLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmsLogTableOrderingComposer
    extends Composer<_$KoinDatabase, $SmsLogTable> {
  $$SmsLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmsLogTableAnnotationComposer
    extends Composer<_$KoinDatabase, $SmsLogTable> {
  $$SmsLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get smsKey =>
      $composableBuilder(column: $table.smsKey, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get timestampMs => $composableBuilder(
    column: $table.timestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get txnId =>
      $composableBuilder(column: $table.txnId, builder: (column) => column);

  GeneratedColumn<int> get processedAt => $composableBuilder(
    column: $table.processedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);
}

class $$SmsLogTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $SmsLogTable,
          SmsLogRow,
          $$SmsLogTableFilterComposer,
          $$SmsLogTableOrderingComposer,
          $$SmsLogTableAnnotationComposer,
          $$SmsLogTableCreateCompanionBuilder,
          $$SmsLogTableUpdateCompanionBuilder,
          (SmsLogRow, BaseReferences<_$KoinDatabase, $SmsLogTable, SmsLogRow>),
          SmsLogRow,
          PrefetchHooks Function()
        > {
  $$SmsLogTableTableManager(_$KoinDatabase db, $SmsLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> smsKey = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> timestampMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> txnId = const Value.absent(),
                Value<int> processedAt = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsLogCompanion(
                smsKey: smsKey,
                sender: sender,
                body: body,
                timestampMs: timestampMs,
                status: status,
                reason: reason,
                txnId: txnId,
                processedAt: processedAt,
                origin: origin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String smsKey,
                required String sender,
                required String body,
                required int timestampMs,
                required String status,
                Value<String?> reason = const Value.absent(),
                Value<String?> txnId = const Value.absent(),
                required int processedAt,
                Value<String> origin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsLogCompanion.insert(
                smsKey: smsKey,
                sender: sender,
                body: body,
                timestampMs: timestampMs,
                status: status,
                reason: reason,
                txnId: txnId,
                processedAt: processedAt,
                origin: origin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmsLogTable, SmsLogRow>(table),
                  BaseReferences<_$KoinDatabase, $SmsLogTable, SmsLogRow>(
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

typedef $$SmsLogTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $SmsLogTable,
      SmsLogRow,
      $$SmsLogTableFilterComposer,
      $$SmsLogTableOrderingComposer,
      $$SmsLogTableAnnotationComposer,
      $$SmsLogTableCreateCompanionBuilder,
      $$SmsLogTableUpdateCompanionBuilder,
      (SmsLogRow, BaseReferences<_$KoinDatabase, $SmsLogTable, SmsLogRow>),
      SmsLogRow,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      Value<int> id,
      required String bank,
      required String accountLast4,
      Value<String?> displayName,
      Value<String> kind,
      Value<int?> latestBalanceMinor,
      Value<int?> latestAvailableMinor,
      Value<int?> latestCreditLimitMinor,
      Value<String?> balanceAsOf,
      Value<bool> hidden,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<int> id,
      Value<String> bank,
      Value<String> accountLast4,
      Value<String?> displayName,
      Value<String> kind,
      Value<int?> latestBalanceMinor,
      Value<int?> latestAvailableMinor,
      Value<int?> latestCreditLimitMinor,
      Value<String?> balanceAsOf,
      Value<bool> hidden,
    });

class $$AccountsTableFilterComposer
    extends Composer<_$KoinDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latestBalanceMinor => $composableBuilder(
    column: $table.latestBalanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latestAvailableMinor => $composableBuilder(
    column: $table.latestAvailableMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latestCreditLimitMinor => $composableBuilder(
    column: $table.latestCreditLimitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get balanceAsOf => $composableBuilder(
    column: $table.balanceAsOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$KoinDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestBalanceMinor => $composableBuilder(
    column: $table.latestBalanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestAvailableMinor => $composableBuilder(
    column: $table.latestAvailableMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latestCreditLimitMinor => $composableBuilder(
    column: $table.latestCreditLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get balanceAsOf => $composableBuilder(
    column: $table.balanceAsOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$KoinDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get latestBalanceMinor => $composableBuilder(
    column: $table.latestBalanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get latestAvailableMinor => $composableBuilder(
    column: $table.latestAvailableMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get latestCreditLimitMinor => $composableBuilder(
    column: $table.latestCreditLimitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get balanceAsOf => $composableBuilder(
    column: $table.balanceAsOf,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $AccountsTable,
          AccountRow,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (
            AccountRow,
            BaseReferences<_$KoinDatabase, $AccountsTable, AccountRow>,
          ),
          AccountRow,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$KoinDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String> accountLast4 = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> latestBalanceMinor = const Value.absent(),
                Value<int?> latestAvailableMinor = const Value.absent(),
                Value<int?> latestCreditLimitMinor = const Value.absent(),
                Value<String?> balanceAsOf = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                bank: bank,
                accountLast4: accountLast4,
                displayName: displayName,
                kind: kind,
                latestBalanceMinor: latestBalanceMinor,
                latestAvailableMinor: latestAvailableMinor,
                latestCreditLimitMinor: latestCreditLimitMinor,
                balanceAsOf: balanceAsOf,
                hidden: hidden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bank,
                required String accountLast4,
                Value<String?> displayName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> latestBalanceMinor = const Value.absent(),
                Value<int?> latestAvailableMinor = const Value.absent(),
                Value<int?> latestCreditLimitMinor = const Value.absent(),
                Value<String?> balanceAsOf = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                bank: bank,
                accountLast4: accountLast4,
                displayName: displayName,
                kind: kind,
                latestBalanceMinor: latestBalanceMinor,
                latestAvailableMinor: latestAvailableMinor,
                latestCreditLimitMinor: latestCreditLimitMinor,
                balanceAsOf: balanceAsOf,
                hidden: hidden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, AccountRow>(table),
                  BaseReferences<_$KoinDatabase, $AccountsTable, AccountRow>(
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

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $AccountsTable,
      AccountRow,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (AccountRow, BaseReferences<_$KoinDatabase, $AccountsTable, AccountRow>),
      AccountRow,
      PrefetchHooks Function()
    >;
typedef $$BalanceSnapshotsTableCreateCompanionBuilder =
    BalanceSnapshotsCompanion Function({
      Value<int> id,
      required String bank,
      Value<String?> accountLast4,
      Value<String?> asOf,
      Value<int?> balanceMinor,
      Value<int?> availableMinor,
      Value<int?> creditLimitMinor,
      required String source,
      Value<String?> txnId,
      Value<String?> smsKey,
    });
typedef $$BalanceSnapshotsTableUpdateCompanionBuilder =
    BalanceSnapshotsCompanion Function({
      Value<int> id,
      Value<String> bank,
      Value<String?> accountLast4,
      Value<String?> asOf,
      Value<int?> balanceMinor,
      Value<int?> availableMinor,
      Value<int?> creditLimitMinor,
      Value<String> source,
      Value<String?> txnId,
      Value<String?> smsKey,
    });

class $$BalanceSnapshotsTableFilterComposer
    extends Composer<_$KoinDatabase, $BalanceSnapshotsTable> {
  $$BalanceSnapshotsTableFilterComposer({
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

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get asOf => $composableBuilder(
    column: $table.asOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BalanceSnapshotsTableOrderingComposer
    extends Composer<_$KoinDatabase, $BalanceSnapshotsTable> {
  $$BalanceSnapshotsTableOrderingComposer({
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

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get asOf => $composableBuilder(
    column: $table.asOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get txnId => $composableBuilder(
    column: $table.txnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BalanceSnapshotsTableAnnotationComposer
    extends Composer<_$KoinDatabase, $BalanceSnapshotsTable> {
  $$BalanceSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => column,
  );

  GeneratedColumn<String> get asOf =>
      $composableBuilder(column: $table.asOf, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get availableMinor => $composableBuilder(
    column: $table.availableMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditLimitMinor => $composableBuilder(
    column: $table.creditLimitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get txnId =>
      $composableBuilder(column: $table.txnId, builder: (column) => column);

  GeneratedColumn<String> get smsKey =>
      $composableBuilder(column: $table.smsKey, builder: (column) => column);
}

class $$BalanceSnapshotsTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $BalanceSnapshotsTable,
          BalanceSnapshotRow,
          $$BalanceSnapshotsTableFilterComposer,
          $$BalanceSnapshotsTableOrderingComposer,
          $$BalanceSnapshotsTableAnnotationComposer,
          $$BalanceSnapshotsTableCreateCompanionBuilder,
          $$BalanceSnapshotsTableUpdateCompanionBuilder,
          (
            BalanceSnapshotRow,
            BaseReferences<
              _$KoinDatabase,
              $BalanceSnapshotsTable,
              BalanceSnapshotRow
            >,
          ),
          BalanceSnapshotRow,
          PrefetchHooks Function()
        > {
  $$BalanceSnapshotsTableTableManager(
    _$KoinDatabase db,
    $BalanceSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BalanceSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BalanceSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BalanceSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String?> accountLast4 = const Value.absent(),
                Value<String?> asOf = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> txnId = const Value.absent(),
                Value<String?> smsKey = const Value.absent(),
              }) => BalanceSnapshotsCompanion(
                id: id,
                bank: bank,
                accountLast4: accountLast4,
                asOf: asOf,
                balanceMinor: balanceMinor,
                availableMinor: availableMinor,
                creditLimitMinor: creditLimitMinor,
                source: source,
                txnId: txnId,
                smsKey: smsKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bank,
                Value<String?> accountLast4 = const Value.absent(),
                Value<String?> asOf = const Value.absent(),
                Value<int?> balanceMinor = const Value.absent(),
                Value<int?> availableMinor = const Value.absent(),
                Value<int?> creditLimitMinor = const Value.absent(),
                required String source,
                Value<String?> txnId = const Value.absent(),
                Value<String?> smsKey = const Value.absent(),
              }) => BalanceSnapshotsCompanion.insert(
                id: id,
                bank: bank,
                accountLast4: accountLast4,
                asOf: asOf,
                balanceMinor: balanceMinor,
                availableMinor: availableMinor,
                creditLimitMinor: creditLimitMinor,
                source: source,
                txnId: txnId,
                smsKey: smsKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BalanceSnapshotsTable, BalanceSnapshotRow>(
                    table,
                  ),
                  BaseReferences<
                    _$KoinDatabase,
                    $BalanceSnapshotsTable,
                    BalanceSnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BalanceSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $BalanceSnapshotsTable,
      BalanceSnapshotRow,
      $$BalanceSnapshotsTableFilterComposer,
      $$BalanceSnapshotsTableOrderingComposer,
      $$BalanceSnapshotsTableAnnotationComposer,
      $$BalanceSnapshotsTableCreateCompanionBuilder,
      $$BalanceSnapshotsTableUpdateCompanionBuilder,
      (
        BalanceSnapshotRow,
        BaseReferences<
          _$KoinDatabase,
          $BalanceSnapshotsTable,
          BalanceSnapshotRow
        >,
      ),
      BalanceSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$BillsTableCreateCompanionBuilder =
    BillsCompanion Function({
      required String billId,
      required String kind,
      required String biller,
      required int amountDueMinor,
      Value<int?> minDueMinor,
      Value<String?> dueDate,
      Value<String?> accountLast4,
      Value<String> status,
      Value<String?> smsKey,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$BillsTableUpdateCompanionBuilder =
    BillsCompanion Function({
      Value<String> billId,
      Value<String> kind,
      Value<String> biller,
      Value<int> amountDueMinor,
      Value<int?> minDueMinor,
      Value<String?> dueDate,
      Value<String?> accountLast4,
      Value<String> status,
      Value<String?> smsKey,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$BillsTableFilterComposer extends Composer<_$KoinDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biller => $composableBuilder(
    column: $table.biller,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountDueMinor => $composableBuilder(
    column: $table.amountDueMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minDueMinor => $composableBuilder(
    column: $table.minDueMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillsTableOrderingComposer
    extends Composer<_$KoinDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get billId => $composableBuilder(
    column: $table.billId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biller => $composableBuilder(
    column: $table.biller,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountDueMinor => $composableBuilder(
    column: $table.amountDueMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minDueMinor => $composableBuilder(
    column: $table.minDueMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsKey => $composableBuilder(
    column: $table.smsKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillsTableAnnotationComposer
    extends Composer<_$KoinDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get billId =>
      $composableBuilder(column: $table.billId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get biller =>
      $composableBuilder(column: $table.biller, builder: (column) => column);

  GeneratedColumn<int> get amountDueMinor => $composableBuilder(
    column: $table.amountDueMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minDueMinor => $composableBuilder(
    column: $table.minDueMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
    column: $table.accountLast4,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get smsKey =>
      $composableBuilder(column: $table.smsKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $BillsTable,
          BillRow,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (BillRow, BaseReferences<_$KoinDatabase, $BillsTable, BillRow>),
          BillRow,
          PrefetchHooks Function()
        > {
  $$BillsTableTableManager(_$KoinDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> billId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> biller = const Value.absent(),
                Value<int> amountDueMinor = const Value.absent(),
                Value<int?> minDueMinor = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> accountLast4 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> smsKey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion(
                billId: billId,
                kind: kind,
                biller: biller,
                amountDueMinor: amountDueMinor,
                minDueMinor: minDueMinor,
                dueDate: dueDate,
                accountLast4: accountLast4,
                status: status,
                smsKey: smsKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String billId,
                required String kind,
                required String biller,
                required int amountDueMinor,
                Value<int?> minDueMinor = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> accountLast4 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> smsKey = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion.insert(
                billId: billId,
                kind: kind,
                biller: biller,
                amountDueMinor: amountDueMinor,
                minDueMinor: minDueMinor,
                dueDate: dueDate,
                accountLast4: accountLast4,
                status: status,
                smsKey: smsKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, BillRow>(table),
                  BaseReferences<_$KoinDatabase, $BillsTable, BillRow>(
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

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $BillsTable,
      BillRow,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (BillRow, BaseReferences<_$KoinDatabase, $BillsTable, BillRow>),
      BillRow,
      PrefetchHooks Function()
    >;
typedef $$MerchantRulesTableCreateCompanionBuilder =
    MerchantRulesCompanion Function({
      required String payeeKey,
      required String category,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MerchantRulesTableUpdateCompanionBuilder =
    MerchantRulesCompanion Function({
      Value<String> payeeKey,
      Value<String> category,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$MerchantRulesTableFilterComposer
    extends Composer<_$KoinDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get payeeKey => $composableBuilder(
    column: $table.payeeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantRulesTableOrderingComposer
    extends Composer<_$KoinDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get payeeKey => $composableBuilder(
    column: $table.payeeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantRulesTableAnnotationComposer
    extends Composer<_$KoinDatabase, $MerchantRulesTable> {
  $$MerchantRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get payeeKey =>
      $composableBuilder(column: $table.payeeKey, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MerchantRulesTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $MerchantRulesTable,
          MerchantRuleRow,
          $$MerchantRulesTableFilterComposer,
          $$MerchantRulesTableOrderingComposer,
          $$MerchantRulesTableAnnotationComposer,
          $$MerchantRulesTableCreateCompanionBuilder,
          $$MerchantRulesTableUpdateCompanionBuilder,
          (
            MerchantRuleRow,
            BaseReferences<
              _$KoinDatabase,
              $MerchantRulesTable,
              MerchantRuleRow
            >,
          ),
          MerchantRuleRow,
          PrefetchHooks Function()
        > {
  $$MerchantRulesTableTableManager(_$KoinDatabase db, $MerchantRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> payeeKey = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantRulesCompanion(
                payeeKey: payeeKey,
                category: category,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String payeeKey,
                required String category,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MerchantRulesCompanion.insert(
                payeeKey: payeeKey,
                category: category,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MerchantRulesTable, MerchantRuleRow>(table),
                  BaseReferences<
                    _$KoinDatabase,
                    $MerchantRulesTable,
                    MerchantRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $MerchantRulesTable,
      MerchantRuleRow,
      $$MerchantRulesTableFilterComposer,
      $$MerchantRulesTableOrderingComposer,
      $$MerchantRulesTableAnnotationComposer,
      $$MerchantRulesTableCreateCompanionBuilder,
      $$MerchantRulesTableUpdateCompanionBuilder,
      (
        MerchantRuleRow,
        BaseReferences<_$KoinDatabase, $MerchantRulesTable, MerchantRuleRow>,
      ),
      MerchantRuleRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$KoinDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$KoinDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$KoinDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$KoinDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$KoinDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$KoinDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$KoinDatabase, $SettingsTable, SettingRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$KoinDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$KoinDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $KoinDatabaseManager {
  final _$KoinDatabase _db;
  $KoinDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$SmsLogTableTableManager get smsLog =>
      $$SmsLogTableTableManager(_db, _db.smsLog);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$BalanceSnapshotsTableTableManager get balanceSnapshots =>
      $$BalanceSnapshotsTableTableManager(_db, _db.balanceSnapshots);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$MerchantRulesTableTableManager get merchantRules =>
      $$MerchantRulesTableTableManager(_db, _db.merchantRules);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
