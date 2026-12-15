import 'dart:io';

const List<int> _sqliteHeaderBytes = <int>[
  0x53, 0x51, 0x4C, 0x69, 0x74, 0x65, 0x20, 0x66, // "SQLite f"
  0x6F, 0x72, 0x6D, 0x61, 0x74, 0x20, 0x33, 0x00, // "ormat 3\0"
];

Future<bool> isSqliteFile(File file) async {
  RandomAccessFile? raf;
  try {
    if (await file.length() < _sqliteHeaderBytes.length) return false;
    raf = await file.open(mode: FileMode.read);
    final bytes = await raf.read(_sqliteHeaderBytes.length);
    if (bytes.length != _sqliteHeaderBytes.length) return false;
    for (var i = 0; i < _sqliteHeaderBytes.length; i++) {
      if (bytes[i] != _sqliteHeaderBytes[i]) return false;
    }
    return true;
  } catch (_) {
    return false;
  } finally {
    try {
      await raf?.close();
    } catch (_) {}
  }
}
