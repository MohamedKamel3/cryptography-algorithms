import '../models/cipher_options.dart';
import '../models/cipher_result.dart';
import '../models/operation_record.dart';

/// Playfair cipher implementation using a 5x5 key square with the classic
/// rule of merging I/J into a single cell.
class PlayfairCipher {
  const PlayfairCipher({this.filler = 'X'});

  final String filler;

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
    return _run(
      plain,
      key,
      options ?? CipherOptions.standard,
      CipherAction.encrypt,
    );
  }

  CipherResult decryptDetailed(
    String cipher,
    String key, {
    CipherOptions? options,
  }) {
    return _run(
      cipher,
      key,
      options ?? CipherOptions.standard,
      CipherAction.decrypt,
    );
  }

  CipherResult _run(
    String text,
    String key,
    CipherOptions options,
    CipherAction action,
  ) {
    final square = _buildSquare(key, options);
    final bigrams = _prepareBigrams(text, options);
    final steps = <String>[];
    final buffer = StringBuffer();
    for (final pair in bigrams) {
      final mapped = _mapPair(pair, square, action);
      steps.add('${pair[0]}${pair[1]} → ${mapped[0]}${mapped[1]}');
      buffer.write(mapped);
    }
    return CipherResult(output: buffer.toString(), steps: steps);
  }

  List<String> _prepareBigrams(String text, CipherOptions options) {
    final sanitized = text
        .toUpperCase()
        .replaceAll('J', 'I')
        .split('')
        .where((c) => c.contains(RegExp('[A-Z]')))
        .toList();
    final result = <String>[];
    for (var i = 0; i < sanitized.length; i += 2) {
      final first = sanitized[i];
      String second;
      if (i + 1 < sanitized.length) {
        second = sanitized[i + 1];
        if (first == second) {
          second = filler;
          i--;
        }
      } else {
        second = filler;
      }
      result.add(first + second);
    }
    return result;
  }

  List<List<String>> _buildSquare(String key, CipherOptions options) {
    final seen = <String>{};
    final letters = <String>[];
    final normalizedKey =
        key.toUpperCase().replaceAll('J', 'I').split('');
    for (final char in normalizedKey) {
      if (_isAlphabetChar(char, options) && seen.add(char)) {
        letters.add(char);
      }
    }
    for (final char in options.alphabet.split('')) {
      final normalized = char == 'J' ? 'I' : char;
      if (_isAlphabetChar(normalized, options) && seen.add(normalized)) {
        letters.add(normalized);
      }
    }
    return List<List<String>>.generate(
      5,
      (row) => letters.sublist(row * 5, row * 5 + 5),
    );
  }

  String _mapPair(
    String pair,
    List<List<String>> square,
    CipherAction action,
  ) {
    final first = _findCoordinates(pair[0], square);
    final second = _findCoordinates(pair[1], square);
    if (first.row == second.row) {
      final shift = action == CipherAction.encrypt ? 1 : -1;
      final row = square[first.row];
      final a = row[(first.col + shift + 5) % 5];
      final b = row[(second.col + shift + 5) % 5];
      return '$a$b';
    }
    if (first.col == second.col) {
      final shift = action == CipherAction.encrypt ? 1 : -1;
      final a = square[(first.row + shift + 5) % 5][first.col];
      final b = square[(second.row + shift + 5) % 5][second.col];
      return '$a$b';
    }
    final a = square[first.row][second.col];
    final b = square[second.row][first.col];
    return '$a$b';
  }

  ({int row, int col}) _findCoordinates(
    String letter,
    List<List<String>> square,
  ) {
    for (var row = 0; row < 5; row++) {
      for (var col = 0; col < 5; col++) {
        if (square[row][col] == letter) {
          return (row: row, col: col);
        }
      }
    }
    throw ArgumentError('Letter $letter not found in key square');
  }

  bool _isAlphabetChar(String char, CipherOptions options) {
    return options.alphabet.contains(char);
  }
}

