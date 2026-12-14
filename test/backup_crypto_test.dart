import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/backup_crypto.dart';

void main() {
  test('encrypt/decrypt round-trip preserves sqlite payload (v2)', () async {
    final crypto = BackupCrypto();
    final plain = utf8.encode('SQLite format 3\x00fake-db-bytes');
    final packed = await crypto.encrypt(plain, passphrase: 'test-passphrase');
    expect(crypto.isEncryptedBackup(packed), isTrue);
    expect(crypto.backupVersion(packed), BackupCrypto.version);
    expect(packed.sublist(0, 4), BackupCrypto.magic);

    final restored = await crypto.decrypt(
      packed,
      passphrase: 'test-passphrase',
    );
    expect(restored, plain);
  });

  test('encrypt uses unique random salt per v2 backup', () async {
    final crypto = BackupCrypto();
    final plain = utf8.encode('SQLite format 3\x00same-payload');
    final a = await crypto.encrypt(plain, passphrase: 'same-password');
    final b = await crypto.encrypt(plain, passphrase: 'same-password');

    final saltA = a.sublist(5, 5 + BackupCrypto.saltLength);
    final saltB = b.sublist(5, 5 + BackupCrypto.saltLength);
    expect(saltA, isNot(equals(saltB)));
  });

  test('decrypt supports legacy v1 container', () async {
    final crypto = BackupCrypto();
    final plain = utf8.encode('SQLite format 3\x00legacy-payload');
    final packed = await crypto.encrypt(
      plain,
      passphrase: 'device-key',
      formatVersion: BackupCrypto.legacyVersion,
    );
    expect(crypto.backupVersion(packed), BackupCrypto.legacyVersion);

    final restored = await crypto.decrypt(packed, passphrase: 'device-key');
    expect(restored, plain);
  });

  test('decrypt throws SecretBoxAuthenticationError on wrong password', () async {
    final crypto = BackupCrypto();
    final plain = utf8.encode('SQLite format 3\x00secret');
    final packed = await crypto.encrypt(plain, passphrase: 'correct');

    await expectLater(
      crypto.decrypt(packed, passphrase: 'wrong'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('isEncryptedBackup rejects raw sqlite header', () {
    final crypto = BackupCrypto();
    expect(
      crypto.isEncryptedBackup(utf8.encode('SQLite format 3\x00')),
      isFalse,
    );
  });
}
