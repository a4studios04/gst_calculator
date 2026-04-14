class FormatUtils {
  static String formatNumber(double amount) {
    // Format to 2 decimal places initially
    String amountStr = amount.toStringAsFixed(2);
    
    // Remove trailing '.00' for clean display of whole numbers
    if (amountStr.endsWith('.00')) {
      amountStr = amountStr.substring(0, amountStr.length - 3);
    }
    
    List<String> parts = amountStr.split('.');
    String intPart = parts[0];
    String decPart = parts.length > 1 ? '.${parts[1]}' : '';

    // Apply Indian Numbering System commas (e.g., 5,00,000)
    RegExp reg = RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))');
    String mathFunc(Match match) => '${match[1]},';
    String formattedInt = intPart.replaceAllMapped(reg, mathFunc);

    return formattedInt + decPart;
  }
}