/// Encapsulates the textual result of a cipher along with optional
/// human-readable steps to display in the UI.
class CipherResult {
  CipherResult({
    required this.output,
    List<String>? steps,
  }) : steps = steps ?? const [];

  final String output;
  final List<String> steps;
}

