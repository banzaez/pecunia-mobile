import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Encrypted Pecunia backup container.
///
/// Layouts:
/// - v1 (legacy device-key): `PEC1` + `0x01` + 12-byte nonce + cipher+mac
/// - v2 (portable password): `PEC1` + `0x02` + 16-byte salt + 12-byte nonce + cipher+mac
/// Legacy raw SQLite `.db` files remain supported by restore paths.
class BackupCrypto {
  BackupCrypto({this._secretKey});

  static const magic = [0x50, 0x45, 0x43, 0x31]; // PEC1
  static const legacyVersion = 1;
  static const version = 2;
  static const saltLength = 16;

  static final List<int> _legacySalt = utf8.encode('pecunia-backup-v1');

  final SecretKey? _secretKey;
  final AesGcm _aes = AesGcm.with256bits();

  /// Returns the container version (`1` or `2`), or `null` if [bytes] is not an
  /// encrypted Pecunia backup.
  int? backupVersion(List<int> bytes) {
    if (bytes.length < magic.length + 1) return null;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return null;
    }
    final ver = bytes[magic.length];
    return (ver == legacyVersion || ver == version) ? ver : null;
  }

  bool isEncryptedBackup(List<int> bytes) => backupVersion(bytes) != null;

  Future<Uint8List> encrypt(
    List<int> plainBytes, {
    required String passphrase,
    int formatVersion = version,
  }) async {
    if (formatVersion != legacyVersion && formatVersion != version) {
      throw ArgumentError.value(
        formatVersion,
        'formatVersion',
        'Unsupported backup version',
      );
    }

    final salt = formatVersion == version
        ? _randomBytes(saltLength)
        : _legacySalt;
    final key = _secretKey ?? await _keyFromPassphrase(passphrase, salt: salt);
    final secretBox = await _aes.encrypt(plainBytes, secretKey: key);
    final nonce = secretBox.nonce;
    final cipherText = secretBox.cipherText;
    final mac = secretBox.mac.bytes;

    return Uint8List.fromList([
      ...magic,
      formatVersion,
      if (formatVersion == version) ...salt,
      ...nonce,
      ...cipherText,
      ...mac,
    ]);
  }

  Future<Uint8List> decrypt(List<int> packed, {required String passphrase}) async {
    final ver = backupVersion(packed);
    if (ver == null) {
      throw const FormatException('Not a Pecunia encrypted backup');
    }

    const headerLen = 4 + 1; // magic + version
    const nonceLen = 12;
    const macLen = 16;
    final saltLen = ver == version ? saltLength : 0;

    if (packed.length < headerLen + saltLen + nonceLen + macLen) {
      throw const FormatException('Encrypted backup is truncated');
    }

    final salt = ver == version
        ? packed.sublist(headerLen, headerLen + saltLen)
        : _legacySalt;
    final offset = headerLen + saltLen;
    final nonce = packed.sublist(offset, offset + nonceLen);
    final body = packed.sublist(offset + nonceLen);
    final cipherText = body.sublist(0, body.length - macLen);
    final macBytes = body.sublist(body.length - macLen);

    final key = _secretKey ?? await _keyFromPassphrase(passphrase, salt: salt);
    final clear = await _aes.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
      secretKey: key,
    );
    return Uint8List.fromList(clear);
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  Future<SecretKey> _keyFromPassphrase(
    String passphrase, {
    required List<int> salt,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
  }
}
