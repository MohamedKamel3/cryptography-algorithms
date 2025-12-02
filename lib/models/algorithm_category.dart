enum AlgorithmCategory {
  monoAlphabetic,
  polyAlphabetic,
  modernSymmetricKeyBlock,
  asymmetric,
}

extension AlgorithmCategoryLocalization on AlgorithmCategory {
  String label(String languageCode) {
    switch (this) {
      case AlgorithmCategory.monoAlphabetic:
        return languageCode == 'ar'
            ? 'شيفرات أحادية الاستبدال'
            : 'Mono-alphabetic ciphers';
      case AlgorithmCategory.polyAlphabetic:
        return languageCode == 'ar'
            ? 'شيفرات متعددة الاستبدال'
            : 'Poly-alphabetic ciphers';
      case AlgorithmCategory.modernSymmetricKeyBlock:
        return languageCode == 'ar'
            ? 'شيفرات حديثة بمفتاح متماثل كتلي'
            : 'Modern symmetric-key block ciphers';
      case AlgorithmCategory.asymmetric:
        return languageCode == 'ar'
            ? 'شيفرات المفتاح العام'
            : 'Asymmetric/Public-key ciphers';
    }
  }
}
