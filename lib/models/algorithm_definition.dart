import 'algorithm_category.dart';

class AlgorithmDefinition {
  const AlgorithmDefinition({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.category,
    required this.route,
    this.exampleInput = 'HELLO WORLD',
    this.exampleParams = const {},
    this.tags = const [],
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final AlgorithmCategory category;
  final String exampleInput;
  final Map<String, String> exampleParams;
  final List<String> tags;
  final String route;

  String name(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;
}

