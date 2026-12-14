import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/backup_crypto.dart';

void main() {
  test('encrypt/decrypt round-trip preserves sqlite payload', () async {
    final crypto = BackupCrypto();
    final plain = utf8.encode('SQLite format 3\x00fake-db-bytes');
    final packed = await crypto.encrypt(plain, passphrase: 'test-passphrase');
    expect(crypto.isEncryptedBackup(packed), isTrue);
    expect(packed.sublist(0, 4), BackupCrypto.magic);

    final restored = await crypto.decrypt(
      packed,
      passphrase: 'test-passphrase',
    );
    expect(restored, plain);
  });

  test('isEncryptedBackup rejects raw sqlite header', () {
    final crypto = BackupCrypto();
    expect(
      crypto.isEncryptedBackup(utf8.encode('SQLite format 3\x00')),
      isFalse,
    );
  });
}
