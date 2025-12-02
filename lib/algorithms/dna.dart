import '../models/cipher_options.dart';
import '../models/cipher_result.dart';

/// Simple DNA-inspired cipher that converts ASCII text into two-bit chunks
/// and maps each chunk onto a nucleotide according to the given mapping.
class DnaCipher {
  DnaCipher({
    Map<String, String>? mapping,
  }) : mapping = mapping ?? defaultMapping {
    if (this.mapping.length != 4) {
      throw ArgumentError('DNA mapping must contain exactly four entries.');
    }
  }

  final Map<String, String> mapping;

  static const defaultMapping = {
    'A': '00',
    'C': '01',
    'G': '10',
    'T': '11',
  };

  String encrypt(
    String plain, {
    CipherOptions? options,
    Map<String, String>? customMapping,
  }) {
    return encryptDetailed(
      plain,
      options: options ?? CipherOptions.standard,
      customMapping: customMapping,
    ).output;
  }

  String decrypt(
    String cipher, {
    CipherOptions? options,
    Map<String, String>? customMapping,
  }) {
    return decryptDetailed(
      cipher,
      options: options ?? CipherOptions.standard,
      customMapping: customMapping,
    ).output;
  }

  CipherResult encryptDetailed(
    String plain, {
    CipherOptions? options,
    Map<String, String>? customMapping,
  }) {
    final resolvedMapping = customMapping ?? mapping;
    if (resolvedMapping.length != 4) {
      throw ArgumentError('Mapping must contain four nucleotides.');
    }
    final inverse = {
      for (final entry in resolvedMapping.entries) entry.value: entry.key,
    };
    if (inverse.length != 4) {
      throw ArgumentError('Mapping values must be unique two-bit strings.');
    }
    final bits = plain.codeUnits
        .map((unit) => unit.toRadixString(2).padLeft(8, '0'))
        .join();
    final steps = <String>[];
    final buffer = StringBuffer();
    for (var i = 0; i < bits.length; i += 2) {
      final chunk = bits.substring(i, i + 2);
      final mapped = inverse[chunk] ??
          (throw ArgumentError('Chunk $chunk missing in mapping'));
      buffer.write(mapped);
      steps.add('$chunk → $mapped');
    }
    return CipherResult(output: buffer.toString(), steps: steps);
  }

  CipherResult decryptDetailed(
    String cipher, {
    CipherOptions? options,
    Map<String, String>? customMapping,
  }) {
    final resolvedMapping = customMapping ?? mapping;
    final steps = <String>[];
    final bitsBuffer = StringBuffer();
    for (final char in cipher.split('')) {
      final mapped = resolvedMapping[char.toUpperCase()];
      if (mapped == null) {
        throw ArgumentError('Character $char not present in mapping.');
      }
      bitsBuffer.write(mapped);
      steps.add('$char → $mapped');
    }
    final bits = bitsBuffer.toString();
    final output = StringBuffer();
    for (var i = 0; i + 8 <= bits.length; i += 8) {
      final byte = bits.substring(i, i + 8);
      output.writeCharCode(int.parse(byte, radix: 2));
    }
    return CipherResult(output: output.toString(), steps: steps);
  }
}

