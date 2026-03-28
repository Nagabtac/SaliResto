class Restaurant {
  final String id;
  final String name;
  final double lat;
  final double lon;
  final String? cuisine;
  final double? rating;
  final String? address;
  final Map<String, dynamic>? tags;
  final bool? isOpen;

  Restaurant({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.cuisine,
    this.rating,
    this.address,
    this.tags,
    this.isOpen,
  });

  factory Restaurant.fromOsmData(Map<String, dynamic> data) {
    final tags = data['tags'] as Map<String, dynamic>? ?? {};
    
    return Restaurant(
      id: data['id'].toString(),
      name: tags['name'] ?? 'Unknown Restaurant',
      lat: data['lat']?.toDouble() ?? 0.0,
      lon: data['lon']?.toDouble() ?? 0.0,
      cuisine: tags['cuisine'] ?? _getCuisineFromTags(tags),
      address: _buildAddress(tags),
      tags: tags,
      isOpen: _parseOpeningHours(tags['opening_hours']),
    );
  }

  static String? _getCuisineFromTags(Map<String, dynamic> tags) {
    if (tags['amenity'] == 'cafe') return 'Cafe';
    if (tags['amenity'] == 'fast_food') return 'Fast Food';
    if (tags['amenity'] == 'restaurant') return 'Restaurant';
    return tags['cuisine'];
  }

  static String? _buildAddress(Map<String, dynamic> tags) {
    List<String> addressParts = [];
    if (tags['addr:housenumber'] != null) addressParts.add(tags['addr:housenumber']);
    if (tags['addr:street'] != null) addressParts.add(tags['addr:street']);
    if (tags['addr:city'] != null) addressParts.add(tags['addr:city']);
    return addressParts.isNotEmpty ? addressParts.join(', ') : null;
  }

  static bool? _parseOpeningHours(String? openingHours) {
    if (openingHours == null) return null;
    // Simple check - in real app, use a proper opening hours parser
    final now = DateTime.now();
    final hour = now.hour;
    return hour >= 6 && hour <= 22; // Assume open 6 AM to 10 PM
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lon': lon,
      'cuisine': cuisine,
      'rating': rating,
      'address': address,
      'tags': tags,
      'isOpen': isOpen,
    };
  }

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      lat: json['lat'],
      lon: json['lon'],
      cuisine: json['cuisine'],
      rating: json['rating'],
      address: json['address'],
      tags: json['tags'],
      isOpen: json['isOpen'],
    );
  }
}