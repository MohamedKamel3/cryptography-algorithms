import 'package:flutter/material.dart';

import '../../algorithms/multiplicative.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class MultiplicativeScreen extends AlgorithmScreenBase {
  const MultiplicativeScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<MultiplicativeScreen> createState() =>
      _MultiplicativeScreenState();
}

class _MultiplicativeScreenState
    extends AlgorithmScreenBaseState<MultiplicativeScreen> {
  final _cipher = const MultiplicativeCipher();

  @override
  List<AlgorithmField> get fields => [
        AlgorithmField(
          id: 'multiplier',
          labelEn: 'Multiplier (a)',
          labelAr: 'المعامل أ',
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
    final multiplier = int.parse(fieldValues['multiplier']!);
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, multiplier, options: options)
        : _cipher.decryptDetailed(text, multiplier, options: options);
  }
}

