/// Math helpers for modular arithmetic used across several cipher classes.
class MathUtils {
  const MathUtils._();

  static int mod(int value, int modulus) {
    final result = value % modulus;
    return result < 0 ? result + modulus : result;
  }

  static int gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final temp = y;
      y = x % y;
      x = temp;
    }
    return x;
  }

  static bool areCoprime(int a, int b) => gcd(a, b) == 1;

  /// Returns the modular inverse of [a] modulo [m] using the extended Euclid
  /// algorithm. Throws [ArgumentError] if the inverse does not exist.
  static int modInverse(int a, int m) {
    var t = 0;
    var newT = 1;
    var r = m;
    var newR = a % m;
    while (newR != 0) {
      final quotient = r ~/ newR;
      (t, newT) = (newT, t - quotient * newT);
      (r, newR) = (newR, r - quotient * newR);
    }
    if (r > 1) {
      throw ArgumentError('No modular inverse for $a mod $m');
    }
    if (t < 0) {
      t += m;
    }
    return t;
  }

  /// Modular exponentiation: computes (base^exponent) mod modulus efficiently.
  /// Works with BigInt for RSA calculations.
  static BigInt modPow(BigInt base, BigInt exponent, BigInt modulus) {
    if (modulus == BigInt.one) {
      return BigInt.zero;
    }
    var result = BigInt.one;
    base = base % modulus;
    while (exponent > BigInt.zero) {
      if (exponent.isOdd) {
        result = (result * base) % modulus;
      }
      exponent = exponent >> 1;
      base = (base * base) % modulus;
    }
    return result;
  }
}

