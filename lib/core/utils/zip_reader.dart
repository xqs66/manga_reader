import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class ZipEntryMeta {
  final String name;
  final int localHeaderOffset;
  final int crc32;
  final int compressedSize;
  final int uncompressedSize;
  final int compressionMethod; // 0=stored, 8=deflated

  const ZipEntryMeta({
    required this.name,
    required this.localHeaderOffset,
    required this.crc32,
    required this.compressedSize,
    required this.uncompressedSize,
    required this.compressionMethod,
  });
}

/// Lightweight ZIP reader that reads only the central directory and
/// decompresses individual entries on demand — avoids reading the
/// entire file into memory.
class ZipReader {
  RandomAccessFile? _raf;
  List<ZipEntryMeta>? _entries;
  late final String _cacheKey;

  /// The central directory includes entry names, sizes and content CRCs.
  String get cacheKey {
    readEntries();
    return _cacheKey;
  }

  static const _maxTailSize = 65535 + 22;

  /// Use the exact buffer passed to the decoder, even if the file has since
  /// been replaced at the same path.
  static String cacheKeyForBytes(Uint8List bytes) {
    final tail = Uint8List.sublistView(
      bytes,
      max(0, bytes.length - _maxTailSize),
    );
    final (offset, size) = _directoryLocation(tail);
    return md5
        .convert(Uint8List.sublistView(bytes, offset, offset + size))
        .toString();
  }

  ZipReader._();

  static Future<ZipReader> open(File file) async {
    final reader = ZipReader._();
    reader._raf = await file.open(mode: FileMode.read);
    return reader;
  }

  void close() {
    _raf?.closeSync();
    _raf = null;
  }

  static (int, int) _directoryLocation(Uint8List tail) {
    var eocdPos = -1;
    for (var i = tail.length - 22; i >= 0; i--) {
      if (tail[i] == 0x50 &&
          tail[i + 1] == 0x4b &&
          tail[i + 2] == 0x05 &&
          tail[i + 3] == 0x06) {
        eocdPos = i;
        break;
      }
    }
    if (eocdPos == -1) throw const FormatException('EOCD record not found');

    final eocd = ByteData.sublistView(tail, eocdPos);
    return (
      eocd.getUint32(16, Endian.little),
      eocd.getUint32(12, Endian.little),
    );
  }

  List<ZipEntryMeta> readEntries() {
    if (_entries != null) return _entries!;

    final fileSize = _raf!.lengthSync();
    final tailSize = min(_maxTailSize, fileSize);
    _raf!.setPositionSync(fileSize - tailSize);
    final (cdOffset, cdSize) = _directoryLocation(_raf!.readSync(tailSize));
    _raf!.setPositionSync(cdOffset);
    final cdBytes = _raf!.readSync(cdSize);
    final cd = ByteData.sublistView(cdBytes);

    final entries = <ZipEntryMeta>[];
    var pos = 0;
    while (pos + 46 <= cd.lengthInBytes) {
      final sig = cd.getUint32(pos, Endian.little);
      if (sig != 0x02014b50) break;

      final compressionMethod = cd.getUint16(pos + 10, Endian.little);
      final compressedSize = cd.getUint32(pos + 20, Endian.little);
      final uncompressedSize = cd.getUint32(pos + 24, Endian.little);
      final filenameLen = cd.getUint16(pos + 28, Endian.little);
      final extraLen = cd.getUint16(pos + 30, Endian.little);
      final commentLen = cd.getUint16(pos + 32, Endian.little);
      final localHeaderOffset = cd.getUint32(pos + 42, Endian.little);

      final nameBytes = cdBytes.sublist(pos + 46, pos + 46 + filenameLen);
      String name;
      try {
        name = utf8.decode(nameBytes);
      } on FormatException {
        // Preserve the previous fallback for legacy non-UTF-8 archives.
        name = String.fromCharCodes(nameBytes);
      }

      entries.add(
        ZipEntryMeta(
          name: name,
          localHeaderOffset: localHeaderOffset,
          crc32: cd.getUint32(pos + 16, Endian.little),
          compressedSize: compressedSize,
          uncompressedSize: uncompressedSize,
          compressionMethod: compressionMethod,
        ),
      );

      pos += 46 + filenameLen + extraLen + commentLen;
    }

    _cacheKey = md5.convert(cdBytes).toString();
    _entries = entries;
    return entries;
  }

  ZipEntryMeta? findEntry(String name) {
    final entries = readEntries();
    for (final e in entries) {
      if (e.name == name) return e;
    }
    return null;
  }

  /// Reads and decompresses a single entry. Returns raw bytes.
  Uint8List readEntryContent(ZipEntryMeta entry) {
    _raf!.setPositionSync(entry.localHeaderOffset);
    final header = _raf!.readSync(30);
    final headerData = ByteData.sublistView(Uint8List.fromList(header));

    final filenameLen = headerData.getUint16(26, Endian.little);
    final extraLen = headerData.getUint16(28, Endian.little);
    final dataOffset = entry.localHeaderOffset + 30 + filenameLen + extraLen;

    _raf!.setPositionSync(dataOffset);
    final compressed = _raf!.readSync(entry.compressedSize);

    if (entry.compressionMethod == 0) {
      return Uint8List.fromList(compressed);
    }
    if (entry.compressionMethod == 8) {
      return Uint8List.fromList(ZLibDecoder(raw: true).convert(compressed));
    }
    throw UnsupportedError(
      'Unsupported compression method: ${entry.compressionMethod}',
    );
  }
}
