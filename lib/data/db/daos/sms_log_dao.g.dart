// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sms_log_dao.dart';

// ignore_for_file: type=lint
mixin _$SmsLogDaoMixin on DatabaseAccessor<KoinDatabase> {
  $SmsLogTable get smsLog => attachedDatabase.smsLog;
  SmsLogDaoManager get managers => SmsLogDaoManager(this);
}

class SmsLogDaoManager {
  final _$SmsLogDaoMixin _db;
  SmsLogDaoManager(this._db);
  $$SmsLogTableTableManager get smsLog =>
      $$SmsLogTableTableManager(_db.attachedDatabase, _db.smsLog);
}
