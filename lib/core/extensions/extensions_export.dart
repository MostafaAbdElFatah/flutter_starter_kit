/// Reduced extensions barrel exposing the subset of extension methods
/// (navigator, context, datetime, iterable) safe to export without pulling in
/// the full [extensions.dart] surface.
library;

export 'context/context_navigator_extension.dart';
export 'context/context_extension.dart';
export 'datetime/datetime_extension.dart';
export 'iterable/iterable_extension.dart';
