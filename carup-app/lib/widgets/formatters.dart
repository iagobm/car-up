String formatCurrency(double value) {
  final fixed = value.toStringAsFixed(2).replaceAll('.', ',');
  return 'R\$ $fixed';
}

String formatRelativeDate(DateTime date) {
  final difference = DateTime.now().difference(date);

  if (difference.inMinutes < 60) {
    return 'agora';
  }

  if (difference.inHours < 24) {
    return '${difference.inHours}h';
  }

  return '${difference.inDays}d';
}
