import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/text_utils.dart';

/// Implements the Vigenère cipher where each plaintext letter is shifted by the
/// alphabetical index of the repeated key character.
class VigenereCipher {
  const VigenereCipher();

  String encrypt(String plain, String key, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      key,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, String key, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      key,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain,
    String key, {
    CipherOptions? options,
  }) {
    return _run(plain, key, options ?? CipherOptions.standard, true);
  }

  CipherResult decryptDetailed(
    String cipher,
    String key, {
    CipherOptions? options,
  }) {
    return _run(cipher, key, options ?? CipherOptions.standard, false);
  }

  CipherResult _run(
    String text,
    String key,
    CipherOptions options,
    bool isEncrypt,
  ) {
    if (key.isEmpty) {
      throw ArgumentError('Key must not be empty');
    }
    final helper = TextUtils(options);
    final keyIndices = key
        .toUpperCase()
        .split('')
        .map((char) {
          final index = options.alphabet.indexOf(char);
          if (index == -1) {
            throw ArgumentError('Invalid key character $char');
          }
          return index;
        })
        .toList();
    final steps = <String>[];
    final output = helper.mapText(text, (index, position) {
      final keyIndex = keyIndices[position % keyIndices.length];
      final mapped = isEncrypt
          ? (index + keyIndex) % options.alphabet.length
          : (index - keyIndex + options.alphabet.length) %
              options.alphabet.length;
      final sign = isEncrypt ? '+' : '-';
      steps.add(
        '($index $sign $keyIndex) mod ${options.alphabet.length} = $mapped',
      );
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }
}

