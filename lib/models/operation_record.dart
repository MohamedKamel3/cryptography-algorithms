import 'dart:convert';

enum CipherAction { encrypt, decrypt }

/// Stores a single run of an algorithm to be shown inside the history panel.
class OperationRecord {
  OperationRecord({
    required this.algorithmId,
    required this.action,
    required this.input,
    required this.parametersSummary,
    required this.output,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  final String algorithmId;
  final CipherAction action;
  final String input;
  final String parametersSummary;
  final String output;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return {
      'algorithmId': algorithmId,
      'action': action.name,
      'input': input,
      'parametersSummary': parametersSummary,
      'output': output,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static OperationRecord fromJson(Map<String, dynamic> json) {
    return OperationRecord(
      algorithmId: json['algorithmId'] as String,
      action: CipherAction.values.firstWhere(
        (value) => value.name == json['action'],
        orElse: () => CipherAction.encrypt,
      ),
      input: json['input'] as String? ?? '',
      parametersSummary: json['parametersSummary'] as String? ?? '',
      output: json['output'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static List<OperationRecord> decodeList(String? encoded) {
    if (encoded == null || encoded.isEmpty) {
      return [];
    }
    final List<dynamic> raw = jsonDecode(encoded) as List<dynamic>;
    return raw
        .map((item) => OperationRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<OperationRecord> entries) {
    return jsonEncode(entries.map((e) => e.toJson()).toList());
  }
}

