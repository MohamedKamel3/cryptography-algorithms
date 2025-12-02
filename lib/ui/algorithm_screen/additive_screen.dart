import 'package:flutter/material.dart';
import '../../algorithms/additive.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class AdditiveScreen extends AlgorithmScreenBase {
  const AdditiveScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<AdditiveScreen> createState() =>
      _AdditiveScreenState();
}

class _AdditiveScreenState extends AlgorithmScreenBaseState<AdditiveScreen> {
  final _cipher = const AdditiveCipher();

  @override
  List<AlgorithmField> get fields => [
    AlgorithmField(
      id: 'shift',
      labelEn: 'Shift',
      labelAr: 'مقدار الإزاحة',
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
    final shift = int.parse(fieldValues['shift']!);
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, shift, options: options)
        : _cipher.decryptDetailed(text, shift, options: options);
  }
}
