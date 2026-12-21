abstract final class StoreLocationHelper {
  const StoreLocationHelper._();

  static const List<String> bantenAreas = [
    'Serang',
    'Pandeglang',
    'Lebak',
    'Tangerang',
    'Cilegon',
    'Anyer',
  ];

  static const String marker = ' • 📍 ';

  static final RegExp _blockPattern = RegExp(
    r'^(.+?) \((-?\d+(?:\.\d+)?), (-?\d+(?:\.\d+)?)\)$',
  );

  static String formatCoord(double value) => value.toStringAsFixed(5);

  static String formatBlock({
    required String label,
    double? latitude,
    double? longitude,
  }) {
    if (latitude != null && longitude != null) {
      return '📍 $label (${formatCoord(latitude)}, ${formatCoord(longitude)})';
    }
    return '📍 $label';
  }

  static String composeAddress({
    required String baseAddress,
    String? label,
    double? latitude,
    double? longitude,
  }) {
    final normalizedLabel = label?.trim() ?? '';
    final hasCoordinates = latitude != null && longitude != null;

    if (normalizedLabel.isEmpty && !hasCoordinates) {
      return baseAddress;
    }

    final effectiveLabel = normalizedLabel.isNotEmpty
        ? normalizedLabel
        : 'Lokasi toko';

    final block = formatBlock(
      label: effectiveLabel,
      latitude: latitude,
      longitude: longitude,
    );

    return '$baseAddress$marker$block';
  }

  static ParsedStoreAddress parse(String? storedAddress) {
    final raw = storedAddress ?? '';
    final index = raw.lastIndexOf(marker);
    if (index == -1) {
      return ParsedStoreAddress(baseAddress: raw);
    }

    final base = raw.substring(0, index).trim();
    final tail = raw.substring(index + marker.length).trim();
    if (tail.isEmpty) return ParsedStoreAddress(baseAddress: base);

    var body = tail;
    if (body.startsWith('📍')) body = body.substring(1).trim();
    if (body.isEmpty) return ParsedStoreAddress(baseAddress: base);

    final match = _blockPattern.firstMatch(body);
    if (match == null) {
      return ParsedStoreAddress(baseAddress: base, label: body);
    }

    return ParsedStoreAddress(
      baseAddress: base,
      label: match.group(1)?.trim(),
      latitude: double.tryParse(match.group(2) ?? ''),
      longitude: double.tryParse(match.group(3) ?? ''),
    );
  }
}

class ParsedStoreAddress {
  const ParsedStoreAddress({
    required this.baseAddress,
    this.label,
    this.latitude,
    this.longitude,
  });

  final String baseAddress;
  final String? label;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => label != null && label!.isNotEmpty;
}
