import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/math_utils.dart';
import '../utils/text_utils.dart';

/// Implements the affine cipher:
/// E(x) = (a * x + b) mod 26
/// D(y) = a^{-1} * (y - b) mod 26
class AffineCipher {
  const AffineCipher();

  String encrypt(String plain, int a, int b, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      a,
      b,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, int a, int b, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      a,
      b,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain,
    int a,
    int b, {
    CipherOptions? options,
  }) {
    final resolved = options ?? CipherOptions.standard;
    if (!MathUtils.areCoprime(a, resolved.alphabet.length)) {
      throw ArgumentError('Parameter a must be coprime with alphabet size.');
    }
    final helper = TextUtils(resolved);
    final steps = <String>[];
    final output = helper.mapText(plain, (index, _) {
      final mapped =
          MathUtils.mod(a * index + b, resolved.alphabet.length);
      steps.add('($a × $index + $b) mod ${resolved.alphabet.length} = $mapped');
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }

  CipherResult decryptDetailed(
    String cipher,
    int a,
    int b, {
    CipherOptions? options,
  }) {
    final resolved = options ?? CipherOptions.standard;
    final inverse =
        MathUtils.modInverse(a, resolved.alphabet.length);
    final helper = TextUtils(resolved);
    final steps = <String>[];
    final output = helper.mapText(cipher, (index, _) {
      final mapped =
          MathUtils.mod(inverse * (index - b), resolved.alphabet.length);
      steps.add(
        '$inverse × ($index - $b) mod ${resolved.alphabet.length} = $mapped',
      );
      return mapped;
    });
    return CipherResult(output: output, steps: steps);
  }
}

