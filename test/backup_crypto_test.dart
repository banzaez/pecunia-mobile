import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/backup_crypto.dart';

void main() {
  test('encrypt/decrypt round-trip preserves sqlite payload (v3)', () async {
    final crypto = BackupCrypto(iterations: 100000);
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

  test('v3 authenticates header via AAD (tampering fails)', () async {
    final crypto = BackupCrypto(iterations: 100000);
    final plain = utf8.encode('SQLite format 3\x00aad-protected');
    final packed = await crypto.encrypt(plain, passphrase: 'secret');
    // Flip a byte in the salt portion of the header
    final tampered = List<int>.from(packed);
    tampered[10] ^= 0xFF;

    await expectLater(
      crypto.decrypt(tampered, passphrase: 'secret'),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test('encrypt uses unique random salt per v3 backup', () async {
    final crypto = BackupCrypto(iterations: 100000);
    final plain = utf8.encode('SQLite format 3\x00same-payload');
    final a = await crypto.encrypt(plain, passphrase: 'same-password');
    final b = await crypto.encrypt(plain, passphrase: 'same-password');

    final saltA = a.sublist(9, 9 + BackupCrypto.saltLength);
    final saltB = b.sublist(9, 9 + BackupCrypto.saltLength);
    expect(saltA, isNot(equals(saltB)));
  });

  test('decrypt supports legacy v1 and v2 containers', () async {
    final crypto = BackupCrypto(iterations: 100000);
    final plain = utf8.encode('SQLite format 3\x00legacy-payload');
    final v1Packed = await crypto.encrypt(
      plain,
      passphrase: 'device-key',
      formatVersion: BackupCrypto.legacyVersion,
    );
    expect(crypto.backupVersion(v1Packed), BackupCrypto.legacyVersion);
    expect(await crypto.decrypt(v1Packed, passphrase: 'device-key'), plain);

    final v2Packed = await crypto.encrypt(
      plain,
      passphrase: 'user-pass',
      formatVersion: BackupCrypto.v2Version,
    );
    expect(crypto.backupVersion(v2Packed), BackupCrypto.v2Version);
    expect(await crypto.decrypt(v2Packed, passphrase: 'user-pass'), plain);
  });

  test(
    'decrypt throws SecretBoxAuthenticationError on wrong password',
    () async {
      final crypto = BackupCrypto(iterations: 100000);
      final plain = utf8.encode('SQLite format 3\x00secret');
      final packed = await crypto.encrypt(plain, passphrase: 'correct');

      await expectLater(
        crypto.decrypt(packed, passphrase: 'wrong'),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test('isEncryptedBackup rejects raw sqlite header', () {
    final crypto = BackupCrypto();
    expect(
      crypto.isEncryptedBackup(utf8.encode('SQLite format 3\x00')),
      isFalse,
    );
  });
}
