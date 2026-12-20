import '../../../extensions/iterable/json_parsing_extensions.dart';
import '../../domain/entities/localized_text.dart';

/// Data-layer representation of a translatable settings field, served by the API
/// as `{"ar": "...", "en": "..."}`.
///
/// Example usage:
/// ```dart
/// final model = LocalizedTextModel.fromJson(json.getMap('our_story'));
/// ```
class LocalizedTextModel extends LocalizedText {
  // ================================
  //          Constructor
  // ================================

  const LocalizedTextModel({required super.ar, required super.en});

  // ================================
  //            Factories
  // ================================

  /// Builds a model from [json], treating a missing object as empty copy.
  factory LocalizedTextModel.fromJson(Map<String, dynamic>? json) =>
      LocalizedTextModel(
        ar: json?.getString('ar', defaultValue: '') ?? '',
        en: json?.getString('en', defaultValue: '') ?? '',
      );

  // ================================
  //           Serialization
  // ================================

  /// Serializes back into the API's JSON shape so the value can be persisted in
  /// the local cache and re-read via [fromJson].
  Map<String, dynamic> toJson() => {'ar': ar, 'en': en};

  LocalizedText toEntity() => LocalizedText(ar: ar, en: en);
}
