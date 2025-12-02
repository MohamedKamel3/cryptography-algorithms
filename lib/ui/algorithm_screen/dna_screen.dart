import 'package:flutter/material.dart';

import '../../algorithms/dna.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class DnaScreen extends AlgorithmScreenBase {
  const DnaScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<DnaScreen> createState() => _DnaScreenState();
}

class _DnaScreenState extends AlgorithmScreenBaseState<DnaScreen> {
  final _cipher = DnaCipher();

  @override
  List<AlgorithmField> get fields => [
    AlgorithmField(
      id: 'a',
      labelEn: 'A mapping',
      labelAr: 'ترميز A',
      validator: _bitValidator,
    ),
    AlgorithmField(
      id: 'c',
      labelEn: 'C mapping',
      labelAr: 'ترميز C',
      validator: _bitValidator,
    ),
    AlgorithmField(
      id: 'g',
      labelEn: 'G mapping',
      labelAr: 'ترميز G',
      validator: _bitValidator,
    ),
    AlgorithmField(
      id: 't',
      labelEn: 'T mapping',
      labelAr: 'ترميز T',
      validator: _bitValidator,
    ),
  ];

  String? _bitValidator(String value) {
    final regex = RegExp(r'^[01]{2}$');
    return regex.hasMatch(value) ? null : 'Use two binary digits (e.g. 00)';
  }

  @override
  List<Widget> buildCustomNotices(String languageCode) {
    return [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.blue.withValues(alpha: 0.1),
        ),
        child: Text(
          languageCode == 'ar'
              ? 'تأكد من أن كل قيمة مكونة من رقمين ثنائيين فريدة.'
              : 'Ensure each nucleotide maps to a unique 2-bit value.',
        ),
      ),
    ];
  }

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final mapping = {
      'A': fieldValues['a'] ?? DnaCipher.defaultMapping['A']!,
      'C': fieldValues['c'] ?? DnaCipher.defaultMapping['C']!,
      'G': fieldValues['g'] ?? DnaCipher.defaultMapping['G']!,
      'T': fieldValues['t'] ?? DnaCipher.defaultMapping['T']!,
    };
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(
            text,
            options: options,
            customMapping: mapping,
          )
        : _cipher.decryptDetailed(
            text,
            options: options,
            customMapping: mapping,
          );
  }
}
