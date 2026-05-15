class TextCleaner {
  static String normalizeLine(String line) {
    // remove extra spaces and problematic unicode characters
    String cleaned = line.replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.trim();
  }
  
  static String fixDigitMistakes(String text) {
    return text
      .replaceAll('O', '0')
      .replaceAll('o', '0')
      .replaceAll('I', '1')
      .replaceAll('l', '1')
      .replaceAll('S', '5')
      .replaceAll('s', '5')
      .replaceAll('B', '8')
      .replaceAll('Z', '2')
      .replaceAll('z', '2');
  }

  static String cleanStrictDigits(String text) {
    String fixed = fixDigitMistakes(text)
        .replaceAll('D', '0')
        .replaceAll('q', '9')
        .replaceAll('g', '9')
        .replaceAll('T', '7');
    // Keep digits, spaces, and hyphens to preserve structure before stripping
    return fixed.replaceAll(RegExp(r'[^0-9\s\-]'), '');
  }
  
  static bool isMostlyDigits(String text) {
    if (text.isEmpty) return false;
    int digitCount = text.replaceAll(RegExp(r'[^0-9]'), '').length;
    return (digitCount / text.length) > 0.6;
  }

  static String contextAwareClean(String text) {
    if (isMostlyDigits(text)) {
      return fixDigitMistakes(text);
    }
    return text;
  }
}
