import '../models/cipher_options.dart';
import '../models/cipher_result.dart';

/// Implements AES (Advanced Encryption Standard) with focus on ShiftRows operation.
/// ShiftRows is one of the four main operations in AES, which cyclically shifts
/// the rows of the state matrix.
class AESCipher {
  const AESCipher();

  String encrypt(String plain, String state, {CipherOptions? options}) {
    return shiftRows(state, options ?? CipherOptions.standard).output;
  }

  String decrypt(String cipher, String state, {CipherOptions? options}) {
    return shiftRowsInv(state, options ?? CipherOptions.standard).output;
  }

  /// Performs ShiftRows operation on a 4x4 state matrix.
  /// Row 0: no shift, Row 1: shift left by 1, Row 2: shift left by 2, Row 3: shift left by 3
  CipherResult shiftRows(String state, CipherOptions options) {
    final steps = <String>[];

    // Parse state (16 bytes = 32 hex chars or 128 bits)
    String stateHex = state.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');
    if (stateHex.length < 32) {
      stateHex = stateHex.padRight(32, '0').substring(0, 32);
    }

    // Convert to 4x4 matrix (column-major order as per AES)
    final matrix = _hexToMatrix(stateHex);

    steps.add('Original State Matrix (4x4):');
    steps.add(_formatMatrix(matrix));

    // Perform ShiftRows
    // Row 0: no shift (0 positions)
    // Row 1: shift left by 1
    // Row 2: shift left by 2
    // Row 3: shift left by 3

    final shifted = List<List<String>>.generate(
      4,
      (i) => List<String>.from(matrix[i]),
    );

    // Row 0: no shift
    steps.add('\nRow 0: No shift (0 positions)');

    // Row 1: shift left by 1
    final row1 = shifted[1];
    final temp1 = row1[0];
    row1[0] = row1[1];
    row1[1] = row1[2];
    row1[2] = row1[3];
    row1[3] = temp1;
    steps.add('Row 1: Shift left by 1 position');
    steps.add('  ${matrix[1].join(' ')} → ${row1.join(' ')}');

    // Row 2: shift left by 2
    final row2 = shifted[2];
    final temp2a = row2[0];
    final temp2b = row2[1];
    row2[0] = row2[2];
    row2[1] = row2[3];
    row2[2] = temp2a;
    row2[3] = temp2b;
    steps.add('Row 2: Shift left by 2 positions');
    steps.add('  ${matrix[2].join(' ')} → ${row2.join(' ')}');

    // Row 3: shift left by 3 (equivalent to shift right by 1)
    final row3 = shifted[3];
    final temp3 = row3[3];
    row3[3] = row3[2];
    row3[2] = row3[1];
    row3[1] = row3[0];
    row3[0] = temp3;
    steps.add('Row 3: Shift left by 3 positions');
    steps.add('  ${matrix[3].join(' ')} → ${row3.join(' ')}');

    steps.add('\nAfter ShiftRows:');
    steps.add(_formatMatrix(shifted));

    // Convert back to hex string
    final output = _matrixToHex(shifted);

    return CipherResult(output: output, steps: steps);
  }

  /// Performs inverse ShiftRows operation (for decryption).
  /// Row 0: no shift, Row 1: shift right by 1, Row 2: shift right by 2, Row 3: shift right by 3
  CipherResult shiftRowsInv(String state, CipherOptions options) {
    final steps = <String>[];

    String stateHex = state.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');
    if (stateHex.length < 32) {
      stateHex = stateHex.padRight(32, '0').substring(0, 32);
    }

    final matrix = _hexToMatrix(stateHex);

    steps.add('Original State Matrix (4x4):');
    steps.add(_formatMatrix(matrix));

    final shifted = List<List<String>>.generate(
      4,
      (i) => List<String>.from(matrix[i]),
    );

    // Row 0: no shift
    steps.add('\nRow 0: No shift (0 positions)');

    // Row 1: shift right by 1
    final row1 = shifted[1];
    final temp1 = row1[3];
    row1[3] = row1[2];
    row1[2] = row1[1];
    row1[1] = row1[0];
    row1[0] = temp1;
    steps.add('Row 1: Shift right by 1 position');
    steps.add('  ${matrix[1].join(' ')} → ${row1.join(' ')}');

    // Row 2: shift right by 2
    final row2 = shifted[2];
    final temp2a = row2[2];
    final temp2b = row2[3];
    row2[2] = row2[0];
    row2[3] = row2[1];
    row2[0] = temp2a;
    row2[1] = temp2b;
    steps.add('Row 2: Shift right by 2 positions');
    steps.add('  ${matrix[2].join(' ')} → ${row2.join(' ')}');

    // Row 3: shift right by 3 (equivalent to shift left by 1)
    final row3 = shifted[3];
    final temp3 = row3[0];
    row3[0] = row3[1];
    row3[1] = row3[2];
    row3[2] = row3[3];
    row3[3] = temp3;
    steps.add('Row 3: Shift right by 3 positions');
    steps.add('  ${matrix[3].join(' ')} → ${row3.join(' ')}');

    steps.add('\nAfter Inverse ShiftRows:');
    steps.add(_formatMatrix(shifted));

    final output = _matrixToHex(shifted);

    return CipherResult(output: output, steps: steps);
  }

  /// Converts hex string to 4x4 matrix (column-major order).
  List<List<String>> _hexToMatrix(String hex) {
    final matrix = List<List<String>>.generate(
      4,
      (_) => List<String>.filled(4, '00'),
    );

    // AES uses column-major order
    for (int col = 0; col < 4; col++) {
      for (int row = 0; row < 4; row++) {
        final index = col * 4 + row;
        if (index * 2 < hex.length) {
          final byte = hex
              .substring(
                index * 2,
                (index * 2 + 2 < hex.length) ? index * 2 + 2 : hex.length,
              )
              .padRight(2, '0');
          matrix[row][col] = byte.toUpperCase();
        }
      }
    }

    return matrix;
  }

  /// Converts 4x4 matrix to hex string (column-major order).
  String _matrixToHex(List<List<String>> matrix) {
    final buffer = StringBuffer();

    // Convert from column-major order
    for (int col = 0; col < 4; col++) {
      for (int row = 0; row < 4; row++) {
        buffer.write(matrix[row][col].padLeft(2, '0'));
      }
    }

    return buffer.toString();
  }

  String _formatMatrix(List<List<String>> matrix) {
    final buffer = StringBuffer();
    for (int row = 0; row < 4; row++) {
      buffer.write('  ${matrix[row].join(' ')}\n');
    }
    return buffer.toString();
  }
}
