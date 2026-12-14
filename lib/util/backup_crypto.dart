import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Encrypted Pecunia backup container.
///
/// Layout: ASCII magic `PEC1` + version byte + 12-byte nonce + cipher+mac bytes.
/// Legacy raw SQLite `.db` files remain supported by restore paths.
class BackupCrypto {
  BackupCrypto({this._secretKey});

  static const magic = [0x50, 0x45, 0x43, 0x31]; // PEC1
  static const version = 1;

  final SecretKey? _secretKey;
  final AesGcm _aes = AesGcm.with256bits();

  bool isEncryptedBackup(List<int> bytes) {
    if (bytes.length < magic.length + 1) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return false;
    }
    return bytes[magic.length] == version;
  }

  Future<Uint8List> encrypt(List<int> plainBytes, {required String passphrase}) async {
    final key = _secretKey ?? await _keyFromPassphrase(passphrase);
    final secretBox = await _aes.encrypt(
      plainBytes,
      secretKey: key,
    );
    final nonce = secretBox.nonce;
    final cipherText = secretBox.cipherText;
    final mac = secretBox.mac.bytes;

    return Uint8List.fromList([
      ...magic,
      version,
      ...nonce,
      ...cipherText,
      ...mac,
    ]);
  }

  Future<Uint8List> decrypt(List<int> packed, {required String passphrase}) async {
    if (!isEncryptedBackup(packed)) {
      throw const FormatException('Not a Pecunia encrypted backup');
    }

    const headerLen = 4 + 1; // magic + version
    const nonceLen = 12;
    const macLen = 16;
    if (packed.length < headerLen + nonceLen + macLen) {
      throw const FormatException('Encrypted backup is truncated');
    }

    final nonce = packed.sublist(headerLen, headerLen + nonceLen);
    final body = packed.sublist(headerLen + nonceLen);
    final cipherText = body.sublist(0, body.length - macLen);
    final macBytes = body.sublist(body.length - macLen);

    final key = _secretKey ?? await _keyFromPassphrase(passphrase);
    final clear = await _aes.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
      secretKey: key,
    );
    return Uint8List.fromList(clear);
  }

  Future<SecretKey> _keyFromPassphrase(String passphrase) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );
    // Static salt is acceptable here: passphrase is a high-entropy device key.
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: utf8.encode('pecunia-backup-v1'),
    );
  }
}
