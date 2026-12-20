import 'package:equatable/equatable.dart';

/// A piece of backend copy served in both supported languages.
///
/// The settings API returns translatable fields as `{"ar": "...", "en": "..."}`
/// objects, so the value object keeps both variants and resolves the right one
/// at render time.
///
/// Example usage:
/// ```dart
/// final story = settings.ourStory.resolve('ar');
/// ```
class LocalizedText extends Equatable {
  // ================================
  //          Constructor
  // ================================

  const LocalizedText({required this.ar, required this.en});

  /// An empty value, used when the API omits the field entirely.
  static const LocalizedText empty = LocalizedText(ar: '', en: '');

  // ================================
  //            Fields
  // ================================

  /// The Arabic variant, or an empty string when the API omits it.
  final String ar;

  /// The English variant, or an empty string when the API omits it.
  final String en;

  // ================================
  //           Behaviour
  // ================================

  /// Returns the variant matching [languageCode] (e.g. `ar`, `en`), falling
  /// back to the other language when the preferred one is empty.
  String resolve(String languageCode) {
    final isArabic = languageCode == 'ar';
    final preferred = isArabic ? ar : en;
    if (preferred.isNotEmpty) return preferred;
    return isArabic ? en : ar;
  }

  /// Whether both variants are empty.
  bool get isEmpty => ar.isEmpty && en.isEmpty;

  // ================================
  //            Equatable
  // ================================

  @override
  List<Object?> get props => [ar, en];
}
