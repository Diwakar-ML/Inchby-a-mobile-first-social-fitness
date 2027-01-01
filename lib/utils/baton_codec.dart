import 'dart:convert';

/// Encoded Baton Handoff payload shared over WhatsApp / Web URL (`?baton=...`)
/// or native mobile deep link (`inchby://baton?data=...`).
class BatonPayload {
  const BatonPayload({
    required this.crewName,
    required this.sender,
    required this.sessionMeters,
    required this.trailMeters,
  });

  final String crewName;
  final String sender;
  final int sessionMeters;
  final int trailMeters;

  Map<String, dynamic> toJson() => {
        'c': crewName,
        's': sender,
        'm': sessionMeters,
        't': trailMeters,
      };

  static BatonPayload? fromJson(Map<String, dynamic> json) {
    final sender = json['s'];
    final crew = json['c'];
    final session = json['m'];
    final trail = json['t'];
    if (sender is! String || crew is! String) return null;
    return BatonPayload(
      crewName: crew,
      sender: sender,
      sessionMeters: (session as num?)?.toInt() ?? 0,
      trailMeters: (trail as num?)?.toInt() ?? 0,
    );
  }
}

class BatonCodec {
  static String encode(BatonPayload payload) {
    final bytes = utf8.encode(jsonEncode(payload.toJson()));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  /// Accepts a raw token, a web URL containing `?baton=`, or `inchby://baton?data=`.
  static BatonPayload? decode(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    String token = trimmed;
    if (trimmed.contains('baton=') || trimmed.contains('data=')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null) {
        token = uri.queryParameters['baton'] ??
            uri.queryParameters['data'] ??
            token;
      }
    }

    try {
      final padded = _padBase64(token);
      final decoded = utf8.decode(base64Url.decode(padded));
      final map = jsonDecode(decoded);
      if (map is Map<String, dynamic>) {
        return BatonPayload.fromJson(map);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static String _padBase64(String value) {
    final mod = value.length % 4;
    if (mod == 0) return value;
    return value + ('=' * (4 - mod));
  }

  static String buildWebUrl(BatonPayload payload) {
    final token = encode(payload);
    return 'https://inchby.app/?baton=$token';
  }

  static String buildDeepLink(BatonPayload payload) {
    final token = encode(payload);
    return 'inchby://baton?data=$token';
  }

  static String buildWhatsAppMessage(BatonPayload payload) {
    final url = buildWebUrl(payload);
    return '${payload.sender} just moved ${payload.crewName} +${payload.sessionMeters} m forward '
        '(now ${payload.trailMeters} / 2,400 m on Sunrise Ridge) on inchby.\n\n'
        'Carry the baton with 5 easy minutes — no pressure, just progress:\n$url';
  }
}
