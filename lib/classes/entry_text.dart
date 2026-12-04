import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/geolocation.dart';

part 'entry_text.freezed.dart';
part 'entry_text.g.dart';

@freezed
abstract class EntryText with _$EntryText {
  const factory({
    required String plainText,
    Geolocation? geolocation,
    String? markdown,
    String? quill,
  }) = _EntryText;

  factory fromJson(Map<String, dynamic> json) => _$EntryTextFromJson(json);
}
