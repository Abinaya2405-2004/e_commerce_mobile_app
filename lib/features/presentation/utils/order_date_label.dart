String orderDateLabel(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return 'Date unavailable';

  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
