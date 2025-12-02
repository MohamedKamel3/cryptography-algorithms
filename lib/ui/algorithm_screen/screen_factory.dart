import '../../models/algorithm_definition.dart';
import 'base_algorithm_screen.dart';
import 'additive_screen.dart';
import 'affine_screen.dart';
import 'autokey_screen.dart';
import 'dna_screen.dart';
import 'multiplicative_screen.dart';
import 'playfair_screen.dart';
import 'rail_fence_screen.dart';
import 'vernam_screen.dart';
import 'vigenere_screen.dart';
import 'des_screen.dart';
import 'aes_screen.dart';
import 'rsa_screen.dart';

class AlgorithmScreenFactory {
  static AlgorithmScreenBase build(AlgorithmDefinition definition) {
    switch (definition.id) {
      case 'additive':
        return AdditiveScreen(definition: definition);
      case 'multiplicative':
        return MultiplicativeScreen(definition: definition);
      case 'affine':
        return AffineScreen(definition: definition);
      case 'playfair':
        return PlayfairScreen(definition: definition);
      case 'dna':
        return DnaScreen(definition: definition);
      case 'vigenere':
        return VigenereScreen(definition: definition);
      case 'autokey':
        return AutokeyScreen(definition: definition);
      case 'vernam':
        return VernamScreen(definition: definition);
      case 'rail_fence':
        return RailFenceScreen(definition: definition);
      case 'des':
        return DESScreen(definition: definition);
      case 'aes':
        return AESScreen(definition: definition);
      case 'rsa':
        return RSAScreen(definition: definition);
      default:
        return AdditiveScreen(definition: definition);
    }
  }
}
