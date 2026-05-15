class RegexPatterns {
  // Card Number: r'(\d[\d\s-]{12,25}\d)'
  static const String cardNumber = r'(\d[\d\s-]{12,25}\d)';
  
  // Expiry Date: r'(0[1-9]|1[0-2])[\/\-]?([0-9]{2})'
  static const String expiryDate = r'(0[1-9]|1[0-2])[\/\-]?([0-9]{2})';
  
  // IFSC Code: r'[A-Z]{4}[0O][A-Z0-9]{6}'
  static const String ifscCode = r'[A-Z]{4}[0O][A-Z0-9]{6}';
}
