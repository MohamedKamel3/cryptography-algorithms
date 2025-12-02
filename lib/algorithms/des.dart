import '../models/cipher_options.dart';
import '../models/cipher_result.dart';

/// Implements DES (Data Encryption Standard) with focus on key generation.
/// DES uses a 64-bit key (56 bits effective + 8 parity bits) to generate
/// 16 round keys through permutation and rotation operations.
class DESCipher {
  const DESCipher();

  // PC-1: Permuted Choice 1 (64-bit key -> 56-bit)
  static const List<int> pc1 = [
    57,
    49,
    41,
    33,
    25,
    17,
    9,
    1,
    58,
    50,
    42,
    34,
    26,
    18,
    10,
    2,
    59,
    51,
    43,
    35,
    27,
    19,
    11,
    3,
    60,
    52,
    44,
    36,
    63,
    55,
    47,
    39,
    31,
    23,
    15,
    7,
    62,
    54,
    46,
    38,
    30,
    22,
    14,
    6,
    61,
    53,
    45,
    37,
    29,
    21,
    13,
    5,
    28,
    20,
    12,
    4,
  ];

  // PC-2: Permuted Choice 2 (56-bit -> 48-bit for round keys)
  static const List<int> pc2 = [
    14,
    17,
    11,
    24,
    1,
    5,
    3,
    28,
    15,
    6,
    21,
    10,
    23,
    19,
    12,
    4,
    26,
    8,
    16,
    7,
    27,
    20,
    13,
    2,
    41,
    52,
    31,
    37,
    47,
    55,
    30,
    40,
    51,
    45,
    33,
    48,
    44,
    49,
    39,
    56,
    34,
    53,
    46,
    42,
    50,
    36,
    29,
    32,
  ];

  // Left rotation schedule for each round
  static const List<int> rotationSchedule = [
    1,
    1,
    2,
    2,
    2,
    2,
    2,
    2,
    1,
    2,
    2,
    2,
    2,
    2,
    2,
    1,
  ];

  String encrypt(String plain, String key, {CipherOptions? options}) {
    return generateKeys(key, options ?? CipherOptions.standard).output;
  }

  String decrypt(String cipher, String key, {CipherOptions? options}) {
    return generateKeys(key, options ?? CipherOptions.standard).output;
  }

  /// Generates 16 round keys from the master key, showing detailed steps.
  CipherResult generateKeys(String key, CipherOptions options) {
    final steps = <String>[];

    // Convert key to binary (64 bits)
    String keyBinary = _hexToBinary(key);
    if (keyBinary.length < 64) {
      // Pad or truncate to 64 bits
      keyBinary = keyBinary.padRight(64, '0').substring(0, 64);
    }

    steps.add('Original 64-bit key: ${_formatBinary(keyBinary, 8)}');

    // Apply PC-1 permutation (64-bit -> 56-bit)
    final permuted56 = _permute(keyBinary, pc1);
    steps.add('After PC-1 (56-bit): ${_formatBinary(permuted56, 7)}');

    // Split into C0 and D0 (28 bits each)
    final c0 = permuted56.substring(0, 28);
    final d0 = permuted56.substring(28);
    steps.add('C0: ${_formatBinary(c0, 7)}');
    steps.add('D0: ${_formatBinary(d0, 7)}');

    // Generate 16 round keys
    String c = c0;
    String d = d0;
    final roundKeys = <String>[];

    for (int round = 0; round < 16; round++) {
      final rotation = rotationSchedule[round];

      // Left rotate C and D
      c = _leftRotate(c, rotation);
      d = _leftRotate(d, rotation);

      steps.add('\nRound ${round + 1}:');
      steps.add('  Rotate left by $rotation positions');
      steps.add('  C${round + 1}: ${_formatBinary(c, 7)}');
      steps.add('  D${round + 1}: ${_formatBinary(d, 7)}');

      // Combine C and D (56 bits)
      final combined = c + d;

      // Apply PC-2 permutation (56-bit -> 48-bit)
      final roundKey = _permute(combined, pc2);
      roundKeys.add(roundKey);

      steps.add('  K${round + 1} (48-bit): ${_formatBinary(roundKey, 6)}');
    }

    // Format output
    final output = roundKeys.map((k) => _binaryToHex(k)).join('\n');

    return CipherResult(output: output, steps: steps);
  }

  String _hexToBinary(String hex) {
    // If already binary, return as is
    if (hex.replaceAll(RegExp(r'[01]'), '').isEmpty) {
      return hex;
    }

    // Convert hex to binary
    final buffer = StringBuffer();
    for (int i = 0; i < hex.length; i++) {
      final char = hex[i].toUpperCase();
      final value = int.tryParse(char, radix: 16) ?? 0;
      buffer.write(value.toRadixString(2).padLeft(4, '0'));
    }
    return buffer.toString();
  }

  String _binaryToHex(String binary) {
    final buffer = StringBuffer();
    for (int i = 0; i < binary.length; i += 4) {
      final nibble = binary
          .substring(i, (i + 4 < binary.length) ? i + 4 : binary.length)
          .padRight(4, '0');
      final value = int.parse(nibble, radix: 2);
      buffer.write(value.toRadixString(16).toUpperCase());
    }
    return buffer.toString();
  }

  String _permute(String input, List<int> table) {
    final output = StringBuffer();
    for (final pos in table) {
      output.write(input[pos - 1]); // DES tables are 1-indexed
    }
    return output.toString();
  }

  String _leftRotate(String bits, int positions) {
    final n = bits.length;
    positions = positions % n;
    return bits.substring(positions) + bits.substring(0, positions);
  }

  String _formatBinary(String binary, int groupSize) {
    final buffer = StringBuffer();
    for (int i = 0; i < binary.length; i += groupSize) {
      if (i > 0) buffer.write(' ');
      final end = (i + groupSize < binary.length)
          ? i + groupSize
          : binary.length;
      buffer.write(binary.substring(i, end));
    }
    return buffer.toString();
  }
}
