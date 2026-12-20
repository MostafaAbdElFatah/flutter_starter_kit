import '../../../utils/log.dart';

mixin EnumKey<T> {
  T get value;
}

extension EnumKeyListX<E extends EnumKey<V>, V> on List<E> {
  /// Returns the enum matching [value].
  /// If [fallback] is provided, returns it when no match is found.
  /// Otherwise throws ArgumentError.
  E byValue(V value, {E? fallback, String? name}) {
    final entityName = name ?? E.toString();
    return firstWhere(
      (e) => e.value == value,
      orElse: () => _resolveFallback(
        fallback,
        entityName,
        reason: 'unknown value: $value',
      ),
    );
  }

  E _resolveFallback(E? fallback, String entityName, {required String reason}) {
    if (fallback == null) throw ArgumentError('$entityName — $reason');
    Log.warning('$entityName — $reason. Using fallback: ${fallback.value}');
    return fallback;
  }
}
