import '../models/cipher_options.dart';

/// Utility helpers for mapping characters to indices within a configurable
/// alphabet.
class AlphabetUtils {
  AlphabetUtils(this.options);

  final CipherOptions options;

  int? indexOf(String char) {
    final normalized = char.toUpperCase();
    final idx = options.alphabet.indexOf(normalized);
    return idx == -1 ? null : idx;
  }

  String charForIndex(int index, {bool lowerCase = false}) {
    final modIndex = index % options.alphabet.length;
    final value = options.alphabet[modIndex];
    return lowerCase ? value.toLowerCase() : value;
  }

  bool isLetter(String char) => indexOf(char) != null;
}

