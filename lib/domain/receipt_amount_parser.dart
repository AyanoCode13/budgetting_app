/// Extracts a likely total amount from OCR receipt text.
///
/// Prefers lines mentioning total/amount/sum, otherwise the largest plausible
/// currency-like number (avoids tiny VAT/tax fragments when a larger total exists).
double? parseReceiptAmount(String ocrText) {
  final lines = ocrText
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  final totalKeywords = RegExp(
    r'\b(total|amount\s*due|amount|sum|balance|grand\s*total|gesamt|somme|total\s*ttc|suma|total\s*plata)\b',
    caseSensitive: false,
  );

  double? fromLabeled;
  for (final line in lines) {
    if (!totalKeywords.hasMatch(line)) continue;
    final amounts = _amountsIn(line);
    if (amounts.isEmpty) continue;
    fromLabeled = amounts.last;
  }
  if (fromLabeled != null && fromLabeled > 0) return fromLabeled;

  final all = <double>[];
  for (final line in lines) {
    all.addAll(_amountsIn(line));
  }
  if (all.isEmpty) return null;
  all.sort();
  final largest = all.last;
  return largest > 0 ? largest : null;
}

List<double> _amountsIn(String line) {
  final matches = RegExp(
    r'(?<![\w.])(\d{1,3}(?:[.,]\d{3})*[.,]\d{2}|\d+[.,]\d{2}|\d+)(?![\w.])',
  ).allMatches(line);
  final results = <double>[];
  for (final m in matches) {
    final raw = m.group(1);
    if (raw == null) continue;
    final parsed = _parseNumber(raw);
    if (parsed != null) results.add(parsed);
  }
  return results;
}

double? _parseNumber(String raw) {
  var s = raw.trim();
  if (s.contains(',') && s.contains('.')) {
    // 1.234,56 vs 1,234.56
    if (s.lastIndexOf(',') > s.lastIndexOf('.')) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else {
      s = s.replaceAll(',', '');
    }
  } else if (s.contains(',')) {
    final parts = s.split(',');
    if (parts.length == 2 && parts[1].length == 2) {
      s = '${parts[0]}.${parts[1]}';
    } else {
      s = s.replaceAll(',', '');
    }
  }
  return double.tryParse(s);
}
