import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/text_utils.dart';

/// Autokey cipher where the key stream is formed by the provided key
/// concatenated with plaintext (encryption) or recovered plaintext (decryption).
class AutokeyCipher {
  const AutokeyCipher();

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
    final keyStream = key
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
    final supplementalPlain = <int>[];
    final steps = <String>[];
    final output = helper.mapText(text, (index, position) {
      if (position >= keyStream.length) {
        final supplementalIndex =
            supplementalPlain[position - keyStream.length];
        keyStream.add(supplementalIndex);
      }
      final keyIndex = keyStream[position];
      final mapped = isEncrypt
          ? (index + keyIndex) % options.alphabet.length
          : (index - keyIndex + options.alphabet.length) %
              options.alphabet.length;
      supplementalPlain.add(isEncrypt ? index : mapped);
      final sign = isEncrypt ? '+' : '-';
      steps.add(
        '($index $sign $keyIndex) mod ${options.alphabet.length} = $mapped',
      );
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }
}

