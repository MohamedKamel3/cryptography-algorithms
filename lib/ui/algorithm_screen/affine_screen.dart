import 'package:flutter/material.dart';

import '../../algorithms/affine.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class AffineScreen extends AlgorithmScreenBase {
  const AffineScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<AffineScreen> createState() =>
      _AffineScreenState();
}

class _AffineScreenState
    extends AlgorithmScreenBaseState<AffineScreen> {
  final _cipher = const AffineCipher();

  @override
  List<AlgorithmField> get fields => [
        AlgorithmField(
          id: 'a',
          labelEn: 'Multiplier (a)',
          labelAr: 'المعامل أ',
          keyboardType: TextInputType.number,
          validator: (value) =>
              int.tryParse(value) == null ? 'Enter an integer' : null,
        ),
        AlgorithmField(
          id: 'b',
          labelEn: 'Shift (b)',
          labelAr: 'الإزاحة ب',
          keyboardType: TextInputType.number,
          validator: (value) =>
              int.tryParse(value) == null ? 'Enter an integer' : null,
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final a = int.parse(fieldValues['a']!);
    final b = int.parse(fieldValues['b']!);
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, a, b, options: options)
        : _cipher.decryptDetailed(text, a, b, options: options);
  }
}

