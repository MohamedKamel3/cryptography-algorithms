import 'package:flutter/material.dart';

class AlgorithmField {
  const AlgorithmField({
    required this.id,
    required this.labelEn,
    required this.labelAr,
    this.hintEn,
    this.hintAr,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  final String id;
  final String labelEn;
  final String labelAr;
  final String? hintEn;
  final String? hintAr;
  final TextInputType keyboardType;
  final String? Function(String value)? validator;

  String label(String languageCode) =>
      languageCode == 'ar' ? labelAr : labelEn;

  String? hint(String languageCode) =>
      languageCode == 'ar' ? hintAr : hintEn;
}

