import '../models/cipher_options.dart';
import 'alphabet_utils.dart';

class TextUtils {
  TextUtils(this.options) : alphabet = AlphabetUtils(options);

  final CipherOptions options;
  final AlphabetUtils alphabet;

  /// Iterates over characters, applying [onLetter] only to alphabet letters.
  /// Non-letters remain unchanged unless [options.ignoreNonLetters] is true.
  String mapText(
    String text,
    int Function(int index, int relativePosition) mapper,
  ) {
    final buffer = StringBuffer();
    var processedCount = 0;
    for (final rune in text.runes) {
      final originalChar = String.fromCharCode(rune);
      final letterIndex = alphabet.indexOf(originalChar);
      if (letterIndex == null) {
        if (!options.ignoreNonLetters) {
          buffer.write(originalChar);
        }
        continue;
      }
      final mappedIndex = mapper(letterIndex, processedCount);
      final shouldLowercase =
          options.preserveCase && _isLowerCase(originalChar);
      final mappedChar =
          alphabet.charForIndex(mappedIndex, lowerCase: shouldLowercase);
      buffer.write(mappedChar);
      processedCount++;
    }
    return buffer.toString();
  }

  bool _isLowerCase(String character) {
    return character == character.toLowerCase();
  }
}

