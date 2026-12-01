/// Arabic text helpers: search normalization and digit conversion.
class Arabic {
  Arabic._();

  static final RegExp _marks = RegExp(
      '[ؐ-ًؚ-ٟۖ-ۜ۟-۪ۤۧۨ-ۭـ۝۞۩]');

  /// Normalizes Arabic for search: removes tashkeel/Quranic marks and tatweel,
  /// unifies alef/hamza/yaa/taa-marbuta variants. Superscript alef becomes "ا"
  /// so Uthmani spellings like "ٱلْعَٰلَمِينَ" match "العالمين".
  static String normalize(String input) {
    final b = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      switch (rune) {
        case 0x0670: // superscript alef
          b.write('ا');
        case 0x06E5: // small waw
          b.write('و');
        case 0x06E6: // small yaa
          b.write('ي');
        case 0x0622 || 0x0623 || 0x0625 || 0x0671 || 0x0672 || 0x0673:
          b.write('ا');
        case 0x0649 || 0x0626 || 0x06CC:
          b.write('ي');
        case 0x0624:
          b.write('و');
        case 0x0629:
          b.write('ه');
        case 0x0621: // standalone hamza dropped
          break;
        default:
          if (!_marks.hasMatch(ch)) b.write(ch);
      }
    }
    return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
  }

  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static String toArabicDigits(int n) =>
      n.toString().split('').map((d) => _digits[int.parse(d)]).join();
}
