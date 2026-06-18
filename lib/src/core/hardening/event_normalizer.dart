import 'normalized_event.dart';

class EventNormalizer {
  static NormalizedEvent normalize(dynamic event) {
    if (event is Map) {
      return NormalizedEvent.fromMap(event);
    }

    return NormalizedEvent(
      status: "unknown",
      message: "Invalid event format",
      raw: {"error": "invalid_format"},
    );
  }

  static Map<String, dynamic> toMap(dynamic event) {
    if (event is Map) {
      return Map<String, dynamic>.from(event);
    }

    throw Exception("Invalid event format: $event");
  }
}
