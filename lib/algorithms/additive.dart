import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/text_utils.dart';

/// Implements the additive (Caesar) cipher where
/// E(x) = (x + shift) mod 26 and D(x) = (x - shift) mod 26.
class AdditiveCipher {
  const AdditiveCipher();

  String encrypt(String plain, int shift, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      shift,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, int shift, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      shift,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain,
    int shift, {
    CipherOptions? options,
  }) {
    final resolved = options ?? CipherOptions.standard;
    final helper = TextUtils(resolved);
    final steps = <String>[];
    final output = helper.mapText(plain, (index, _) {
      final mapped = (index + shift) % resolved.alphabet.length;
      steps.add('($index + $shift) mod ${resolved.alphabet.length} = $mapped');
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }

  CipherResult decryptDetailed(
    String cipher,
    int shift, {
    CipherOptions? options,
  }) {
    return encryptDetailed(cipher, -shift, options: options);
  }
}
