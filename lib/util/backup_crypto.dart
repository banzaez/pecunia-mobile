import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Encrypted Pecunia backup container.
///
/// Layouts:
/// - v1 (legacy device-key): `PEC1` + `0x01` + 12-byte nonce + cipher+mac
/// - v2 (legacy portable password): `PEC1` + `0x02` + 16-byte salt + 12-byte nonce + cipher+mac
/// - v3 (hardened portable password): `PEC1` + `0x03` + 4-byte uint32 BE iterations +
///   16-byte salt + 12-byte nonce + cipher+mac (header authenticated via AAD)
/// Legacy raw SQLite `.db` files remain supported by restore paths.
class BackupCrypto {
  BackupCrypto({
    this._secretKey,
    this.iterations = defaultIterations,
  });

  static const magic = [0x50, 0x45, 0x43, 0x31]; // PEC1
  static const legacyVersion = 1;
  static const v2Version = 2;
  static const version = 3;
  static const saltLength = 16;
  static const defaultIterations = 600000;
  static const minV3Iterations = 100000;
  static const maxV3Iterations = 5000000;

  static final List<int> _legacySalt = utf8.encode('pecunia-backup-v1');

  final SecretKey? _secretKey;
  final int iterations;
  final AesGcm _aes = AesGcm.with256bits();

  static bool requiresPassword(int ver) => ver >= v2Version;

  /// Returns the container version (`1`, `2`, or `3`), or `null` if [bytes] is
  /// not an encrypted Pecunia backup.
  int? backupVersion(List<int> bytes) {
    if (bytes.length < magic.length + 1) return null;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return null;
    }
    final ver = bytes[magic.length];
    return (ver == legacyVersion || ver == v2Version || ver == version)
        ? ver
        : null;
  }

  bool isEncryptedBackup(List<int> bytes) => backupVersion(bytes) != null;

  Future<Uint8List> encrypt(
    List<int> plainBytes, {
    required String passphrase,
    int formatVersion = version,
  }) async {
    if (formatVersion != legacyVersion &&
        formatVersion != v2Version &&
        formatVersion != version) {
      throw ArgumentError.value(
        formatVersion,
        'formatVersion',
        'Unsupported backup version',
      );
    }

    final salt = formatVersion >= v2Version
        ? _randomBytes(saltLength)
        : _legacySalt;
    final iterCount = formatVersion == version ? iterations : 100000;
    final header = <int>[
      ...magic,
      formatVersion,
      if (formatVersion == version) ..._uint32BE(iterCount),
      if (formatVersion >= v2Version) ...salt,
    ];

    final key = _secretKey ??
        await _keyFromPassphrase(
          passphrase,
          salt: salt,
          iterations: iterCount,
        );
    final secretBox = await _aes.encrypt(
      plainBytes,
      secretKey: key,
      aad: formatVersion == version ? header : const <int>[],
    );

    return Uint8List.fromList([
      ...header,
      ...secretBox.nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);
  }

  Future<Uint8List> decrypt(List<int> packed, {required String passphrase}) async {
    final ver = backupVersion(packed);
    if (ver == null) {
      throw const FormatException('Not a Pecunia encrypted backup');
    }

    const prefixLen = 4 + 1; // magic + version
    const iterLen = 4;
    const nonceLen = 12;
    const macLen = 16;

    final int iterCount;
    final int saltOffset;
    if (ver == version) {
      if (packed.length < prefixLen + iterLen + saltLength + nonceLen + macLen) {
        throw const FormatException('Encrypted backup is truncated');
      }
      iterCount = _readUint32BE(packed, prefixLen);
      if (iterCount < minV3Iterations || iterCount > maxV3Iterations) {
        throw const FormatException('Unsupported KDF iteration count');
      }
      saltOffset = prefixLen + iterLen;
    } else {
      iterCount = 100000;
      saltOffset = prefixLen;
    }

    final saltLen = ver >= v2Version ? saltLength : 0;
    final headerLen = saltOffset + saltLen;
    if (packed.length < headerLen + nonceLen + macLen) {
      throw const FormatException('Encrypted backup is truncated');
    }

    final salt = ver >= v2Version
        ? packed.sublist(saltOffset, headerLen)
        : _legacySalt;
    final header = packed.sublist(0, headerLen);
    final nonce = packed.sublist(headerLen, headerLen + nonceLen);
    final body = packed.sublist(headerLen + nonceLen);
    final cipherText = body.sublist(0, body.length - macLen);
    final macBytes = body.sublist(body.length - macLen);

    final key = _secretKey ??
        await _keyFromPassphrase(
          passphrase,
          salt: salt,
          iterations: iterCount,
        );
    final clear = await _aes.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
      secretKey: key,
      aad: ver == version ? header : const <int>[],
    );
    return Uint8List.fromList(clear);
  }

  static List<int> _uint32BE(int value) {
    final bd = ByteData(4)..setUint32(0, value, Endian.big);
    return bd.buffer.asUint8List();
  }

  static int _readUint32BE(List<int> bytes, int offset) {
    final bd = ByteData.sublistView(Uint8List.fromList(bytes.sublist(offset, offset + 4)));
    return bd.getUint32(0, Endian.big);
  }

  List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  Future<SecretKey> _keyFromPassphrase(
    String passphrase, {
    required List<int> salt,
    required int iterations,
  }) async {
    final passphraseBytes = utf8.encode(passphrase);
    final saltCopy = List<int>.from(salt);
    final derivedBytes = await Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );
      final key = await pbkdf2.deriveKey(
        secretKey: SecretKey(passphraseBytes),
        nonce: saltCopy,
      );
      return key.extractBytes();
    });
    return SecretKey(derivedBytes);
  }
}
