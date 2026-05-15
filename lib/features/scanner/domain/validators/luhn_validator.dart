class LuhnValidator {
  static bool isValidCard(String cardNumber) {
    // Clean string: remove spaces and dashes
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[\s\-]'), '');
    
    // Check length
    if (cleanNumber.length < 13 || cleanNumber.length > 19) return false;
    
    // Check digits only
    if (!RegExp(r'^\d+$').hasMatch(cleanNumber)) return false;

    int sum = 0;
    bool alternate = false;
    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int n = int.parse(cleanNumber[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return (sum % 10 == 0);
  }
}
