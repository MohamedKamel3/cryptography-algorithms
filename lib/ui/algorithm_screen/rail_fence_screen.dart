import 'package:flutter/material.dart';

import '../../algorithms/rail_fence.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class RailFenceScreen extends AlgorithmScreenBase {
  const RailFenceScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<RailFenceScreen> createState() =>
      _RailFenceScreenState();
}

class _RailFenceScreenState
    extends AlgorithmScreenBaseState<RailFenceScreen> {
  final _cipher = const RailFenceCipher();

  @override
  List<AlgorithmField> get fields => [
        AlgorithmField(
          id: 'rails',
          labelEn: 'Number of rails',
          labelAr: 'عدد السكك',
          keyboardType: TextInputType.number,
          validator: (value) {
            final parsed = int.tryParse(value);
            if (parsed == null || parsed < 2) {
              return 'Enter integer ≥ 2';
            }
            return null;
          },
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final rails = int.parse(fieldValues['rails']!);
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, rails, options: options)
        : _cipher.decryptDetailed(text, rails, options: options);
  }
}

