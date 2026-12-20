String extractString(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  if (value is num) return value.toString();
  if (value is Map) {
    if (value.containsKey('ar')) return value['ar']?.toString() ?? '';
    if (value.containsKey('en')) return value['en']?.toString() ?? '';
    if (value.values.isNotEmpty) return value.values.first?.toString() ?? '';
  }
  return '';
}

String? extractNullableString(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is num) return value.toString();
  if (value is Map) {
    if (value.containsKey('ar')) return value['ar']?.toString();
    if (value.containsKey('en')) return value['en']?.toString();
    if (value.values.isNotEmpty) return value.values.first?.toString();
  }
  return value.toString();
}
