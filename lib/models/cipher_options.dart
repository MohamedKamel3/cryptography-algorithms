/// Represents user-configurable toggles that influence how text is processed
/// before/after running a cipher.
class CipherOptions {
  const CipherOptions({
    this.ignoreNonLetters = false,
    this.preserveCase = true,
    this.alphabet = defaultAlphabet,
    this.stripSpaces = false,
  });

  static const defaultAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  final bool ignoreNonLetters;
  final bool preserveCase;
  final bool stripSpaces;
  final String alphabet;

  static const standard = CipherOptions();

  CipherOptions copyWith({
    bool? ignoreNonLetters,
    bool? preserveCase,
    bool? stripSpaces,
    String? alphabet,
  }) {
    return CipherOptions(
      ignoreNonLetters: ignoreNonLetters ?? this.ignoreNonLetters,
      preserveCase: preserveCase ?? this.preserveCase,
      stripSpaces: stripSpaces ?? this.stripSpaces,
      alphabet: alphabet ?? this.alphabet,
    );
  }
}

