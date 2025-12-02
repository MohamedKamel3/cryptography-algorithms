import '../models/cipher_options.dart';
import '../models/cipher_result.dart';

/// Rail Fence transposition cipher implemented with zig-zag patterning.
class RailFenceCipher {
  const RailFenceCipher();

  String encrypt(String plain, int rails, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      rails,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, int rails, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      rails,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain,
    int rails, {
    CipherOptions? options,
  }) {
    return _encrypt(plain, rails, options ?? CipherOptions.standard);
  }

  CipherResult decryptDetailed(
    String cipher,
    int rails, {
    CipherOptions? options,
  }) {
    return _decrypt(cipher, rails, options ?? CipherOptions.standard);
  }

  CipherResult _encrypt(
    String text,
    int rails,
    CipherOptions options,
  ) {
    if (rails < 2) {
      throw ArgumentError('Rails must be at least 2.');
    }
    final sanitized = options.stripSpaces ? text.replaceAll(' ', '') : text;
    final fence = List.generate(rails, (_) => StringBuffer());
    final steps = <String>[];
    var row = 0;
    var direction = 1;
    for (var i = 0; i < sanitized.length; i++) {
      final char = sanitized[i];
      fence[row].write(char);
      steps.add('Placed "$char" on rail ${row + 1}');
      if (row == 0) {
        direction = 1;
      } else if (row == rails - 1) {
        direction = -1;
      }
      row += direction;
    }
    final cipher = fence.map((buffer) => buffer.toString()).join();
    return CipherResult(output: cipher, steps: steps);
  }

  CipherResult _decrypt(
    String cipher,
    int rails,
    CipherOptions options,
  ) {
    if (rails < 2) {
      throw ArgumentError('Rails must be at least 2.');
    }
    final length = cipher.length;
    final pattern = List<int>.filled(length, 0);
    var row = 0;
    var direction = 1;
    for (var i = 0; i < length; i++) {
      pattern[i] = row;
      if (row == 0) {
        direction = 1;
      } else if (row == rails - 1) {
        direction = -1;
      }
      row += direction;
    }
    final railLengths = List<int>.filled(rails, 0);
    for (final value in pattern) {
      railLengths[value]++;
    }
    final railsContent = <String>[];
    var index = 0;
    for (final count in railLengths) {
      railsContent.add(cipher.substring(index, index + count));
      index += count;
    }
    final railPositions = List<int>.filled(rails, 0);
    final buffer = StringBuffer();
    final steps = <String>[];
    for (final targetRow in pattern) {
      final letter =
          railsContent[targetRow][railPositions[targetRow]];
      railPositions[targetRow]++;
      buffer.write(letter);
      steps.add('Picked "$letter" from rail ${targetRow + 1}');
    }
    return CipherResult(output: buffer.toString(), steps: steps);
  }
}

