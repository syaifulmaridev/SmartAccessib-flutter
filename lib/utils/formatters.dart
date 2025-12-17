String formatDateTime(DateTime dateTime) {
  final d = dateTime;
  final two = (int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}-${two(d.month)}-${d.year} ${two(d.hour)}:${two(d.minute)}';
}

String formatDate(DateTime dateTime) {
  final d = dateTime;
  final two = (int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}-${two(d.month)}-${d.year}';
}
