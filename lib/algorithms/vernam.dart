import 'dart:convert';

import '../models/cipher_options.dart';
import '../models/cipher_result.dart';

/// Vernam (one-time pad) cipher implemented as XOR on UTF-8 bytes.
/// Output is presented as uppercase hexadecimal for readability.
class VernamCipher {
  const VernamCipher();

  String encrypt(String plain, String key, {CipherOptions? options}) {
    return encryptDetailed(plain, key).output;
  }

  String decrypt(String cipherHex, String key, {CipherOptions? options}) {
    return decryptDetailed(cipherHex, key).output;
  }

  CipherResult encryptDetailed(
    String plain,
    String key, {
    CipherOptions? unusedOptions,
  }) {
    final plainBytes = utf8.encode(plain);
    final keyBytes = utf8.encode(key);
    if (keyBytes.length < plainBytes.length) {
      throw ArgumentError('Key must be at least as long as the message.');
    }
    final steps = <String>[];
    final buffer = StringBuffer();
    for (var i = 0; i < plainBytes.length; i++) {
      final xorValue = plainBytes[i] ^ keyBytes[i];
      buffer.write(xorValue.toRadixString(16).padLeft(2, '0'));
      steps.add('${plainBytes[i]} XOR ${keyBytes[i]} = $xorValue');
    }
    final hexOutput = buffer.toString().toUpperCase();
    return CipherResult(output: hexOutput, steps: steps);
  }

  CipherResult decryptDetailed(
    String cipherHex,
    String key, {
    CipherOptions? unusedOptions,
  }) {
    final sanitized = cipherHex.replaceAll(RegExp(r'\s+'), '');
    if (sanitized.length.isOdd) {
      throw ArgumentError('Ciphertext must contain pairs of hex digits.');
    }
    final cipherBytes = _hexToBytes(sanitized);
    final keyBytes = utf8.encode(key);
    if (keyBytes.length < cipherBytes.length) {
      throw ArgumentError('Key must be at least as long as the ciphertext.');
    }
    final steps = <String>[];
    final plainBytes = List<int>.generate(cipherBytes.length, (index) {
      final value = cipherBytes[index] ^ keyBytes[index];
      steps.add('${cipherBytes[index]} XOR ${keyBytes[index]} = $value');
      return value;
    });
    final decoded = utf8.decode(plainBytes, allowMalformed: true);
    return CipherResult(output: decoded, steps: steps);
  }

  List<int> _hexToBytes(String hex) {
    final bytes = <int>[];
    for (var i = 0; i < hex.length; i += 2) {
      bytes.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return bytes;
  }
}

