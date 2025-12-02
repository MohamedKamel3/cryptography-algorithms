import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../utils/math_utils.dart';

/// Implements RSA (Rivest–Shamir–Adleman) public-key cryptosystem.
/// RSA uses modular exponentiation with public and private keys.
class RSACipher {
  const RSACipher();

  String encrypt(String plain, String publicKey, {CipherOptions? options}) {
    return encryptDetailed(
      plain,
      publicKey,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  String decrypt(String cipher, String privateKey, {CipherOptions? options}) {
    return decryptDetailed(
      cipher,
      privateKey,
      options: options ?? CipherOptions.standard,
    ).output;
  }

  /// Encrypts plaintext using RSA public key (n, e).
  /// Format: "n,e" or "n e" where n is modulus and e is public exponent.
  CipherResult encryptDetailed(
    String plain,
    String publicKey, {
    CipherOptions? options,
  }) {
    final steps = <String>[];
    final options_ = options ?? CipherOptions.standard;

    // Parse public key (n, e)
    final keyParts = publicKey.replaceAll(RegExp(r'[^0-9,]'), '').split(',');
    if (keyParts.length < 2) {
      // Try space-separated
      final spaceParts = publicKey.split(RegExp(r'\s+'));
      if (spaceParts.length >= 2) {
        keyParts.clear();
        keyParts.addAll(spaceParts.take(2));
      }
    }

    if (keyParts.length < 2) {
      throw ArgumentError('Public key must be in format "n,e" or "n e"');
    }

    final n = BigInt.tryParse(keyParts[0]) ?? BigInt.zero;
    final e = BigInt.tryParse(keyParts[1]) ?? BigInt.zero;

    if (n == BigInt.zero || e == BigInt.zero) {
      throw ArgumentError('Invalid public key values');
    }

    steps.add('Public Key: (n = $n, e = $e)');
    steps.add('');

    // Convert plaintext to numbers
    final plainUpper = plain.toUpperCase();
    final numbers = <int>[];

    for (int i = 0; i < plainUpper.length; i++) {
      final char = plainUpper[i];
      final index = options_.alphabet.indexOf(char);
      if (index != -1) {
        numbers.add(index);
      }
    }

    steps.add('Plaintext: $plain');
    steps.add('Converted to numbers: ${numbers.join(", ")}');
    steps.add('');

    // Encrypt each number: c = m^e mod n
    final cipherNumbers = <BigInt>[];
    for (int i = 0; i < numbers.length; i++) {
      final m = BigInt.from(numbers[i]);
      if (m >= n) {
        throw ArgumentError(
          'Message value $m must be less than modulus $n',
        );
      }

      // Compute m^e mod n using modular exponentiation
      final c = MathUtils.modPow(m, e, n);
      cipherNumbers.add(c);

      steps.add('Character ${i + 1}: ${plainUpper[i]} = $m');
      steps.add('  Encryption: $m^$e mod $n');
      steps.add('  = $c');
      steps.add('');
    }

    // Format output
    final output = cipherNumbers.map((c) => c.toString()).join(' ');

    steps.add('Ciphertext: $output');

    return CipherResult(output: output, steps: steps);
  }

  /// Decrypts ciphertext using RSA private key (n, d).
  /// Format: "n,d" or "n d" where n is modulus and d is private exponent.
  CipherResult decryptDetailed(
    String cipher,
    String privateKey, {
    CipherOptions? options,
  }) {
    final steps = <String>[];
    final options_ = options ?? CipherOptions.standard;

    // Parse private key (n, d)
    final keyParts = privateKey.replaceAll(RegExp(r'[^0-9,]'), '').split(',');
    if (keyParts.length < 2) {
      // Try space-separated
      final spaceParts = privateKey.split(RegExp(r'\s+'));
      if (spaceParts.length >= 2) {
        keyParts.clear();
        keyParts.addAll(spaceParts.take(2));
      }
    }

    if (keyParts.length < 2) {
      throw ArgumentError('Private key must be in format "n,d" or "n d"');
    }

    final n = BigInt.tryParse(keyParts[0]) ?? BigInt.zero;
    final d = BigInt.tryParse(keyParts[1]) ?? BigInt.zero;

    if (n == BigInt.zero || d == BigInt.zero) {
      throw ArgumentError('Invalid private key values');
    }

    steps.add('Private Key: (n = $n, d = $d)');
    steps.add('');

    // Parse ciphertext numbers
    final cipherNumbers = cipher
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((s) => BigInt.tryParse(s) ?? BigInt.zero)
        .where((b) => b != BigInt.zero)
        .toList();

    if (cipherNumbers.isEmpty) {
      throw ArgumentError('Invalid ciphertext format');
    }

    steps.add('Ciphertext: ${cipherNumbers.join(" ")}');
    steps.add('');

    // Decrypt each number: m = c^d mod n
    final plainNumbers = <int>[];
    for (int i = 0; i < cipherNumbers.length; i++) {
      final c = cipherNumbers[i];

      // Compute c^d mod n using modular exponentiation
      final m = MathUtils.modPow(c, d, n);
      final mInt = m.toInt();

      if (mInt >= options_.alphabet.length) {
        throw ArgumentError(
          'Decrypted value $mInt is out of alphabet range',
        );
      }

      plainNumbers.add(mInt);

      steps.add('Cipher ${i + 1}: $c');
      steps.add('  Decryption: $c^$d mod $n');
      steps.add('  = $m');
      steps.add('  Character: ${options_.alphabet[mInt]}');
      steps.add('');
    }

    // Convert numbers back to text
    final output = plainNumbers
        .map((n) => options_.alphabet[n])
        .join('');

    steps.add('Plaintext: $output');

    return CipherResult(output: output, steps: steps);
  }
}

