import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/text_utils.dart';
import '../utils/math_utils.dart';

/// Implements the multiplicative cipher where
/// E(x) = (a * x) mod 26 and requires gcd(a, 26) = 1.
class MultiplicativeCipher {
  const MultiplicativeCipher();

  String encrypt(String plain, int multiplier, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      multiplier,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, int multiplier, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      multiplier,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain,
    int multiplier, {
    CipherOptions? options,
  }) {
    final resolved = options ?? CipherOptions.standard;
    if (!MathUtils.areCoprime(multiplier, resolved.alphabet.length)) {
      throw ArgumentError('Multiplier must be coprime with alphabet length');
    }
    final helper = TextUtils(resolved);
    final steps = <String>[];
    final output = helper.mapText(plain, (index, _) {
      final mapped =
          (multiplier * index) % resolved.alphabet.length;
      steps.add('($multiplier × $index) mod ${resolved.alphabet.length} = $mapped');
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }

  CipherResult decryptDetailed(
    String cipher,
    int multiplier, {
    CipherOptions? options,
  }) {
    final resolved = options ?? CipherOptions.standard;
    final inverse =
        MathUtils.modInverse(multiplier, resolved.alphabet.length);
    final helper = TextUtils(resolved);
    final steps = <String>[];
    final output = helper.mapText(cipher, (index, _) {
      final mapped = (inverse * index) % resolved.alphabet.length;
      steps.add('($inverse × $index) mod ${resolved.alphabet.length} = $mapped');
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }
}

