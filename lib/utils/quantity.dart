String formatQuantity(double magnitude, String unit) {
  final formattedMagnitude = magnitude == magnitude.roundToDouble()
      ? magnitude.toInt().toString()
      : magnitude.toString();
  return unit == 'count' ? formattedMagnitude : '$formattedMagnitude $unit';
}

String normalizeQuantityUnit(String value) {
  switch (value.trim().toLowerCase()) {
    case '':
      return 'count';
    case 'kg':
      return 'kg';
    case 'g':
      return 'g';
    case 'l':
      return 'L';
    case 'count':
      return 'count';
    default:
      return value.trim();
  }
}
