class Restaurant {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String? type;
  final String? municipality;
  final String? category;
  final String? cuisine;
  final String? address;
  final Map<String, dynamic>? tags;

  Restaurant({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.type,
    this.municipality,
    this.category,
    this.cuisine,
    this.address,
    this.tags,
  });

  factory Restaurant.fromOsmData(Map<String, dynamic> data) {
    final tags = data['tags'] as Map<String, dynamic>? ?? {};
    
    return Restaurant(
      id: data['id'].toString(),
      name: tags['name'] ?? 'Unknown Restaurant',
      latitude: data['lat']?.toDouble() ?? 0.0,
      longitude: data['lon']?.toDouble() ?? 0.0,
      type: _getTypeFromTags(tags),
      municipality: _getMunicipalityFromTags(tags),
      category: _getCategoryFromTags(tags),
      cuisine: tags['cuisine'],
      address: _buildAddress(tags),
      tags: tags,
    );
  }

  static String _getTypeFromTags(Map<String, dynamic> tags) {
    final amenity = tags['amenity'];
    if (amenity == 'cafe') return 'Café';
    if (amenity == 'fast_food') return 'Fast Food';
    if (amenity == 'bar') return 'Bar';
    if (amenity == 'food_court') return 'Food Court';
    if (amenity == 'restaurant') {
      if (tags['cuisine'] != null) {
        return '${_capitalizeCuisine(tags['cuisine'])} Restaurant';
      }
      return 'Restaurant';
    }
    return 'Restaurant';
  }

  static String _getMunicipalityFromTags(Map<String, dynamic> tags) {
    // Try to get municipality from various address tags
    if (tags['addr:city'] != null) return tags['addr:city'];
    if (tags['addr:municipality'] != null) return tags['addr:municipality'];
    
    // Common La Union municipalities
    final address = tags['addr:full'] ?? tags['address'] ?? '';
    if (address.toString().toLowerCase().contains('san juan')) return 'San Juan';
    if (address.toString().toLowerCase().contains('san fernando')) return 'San Fernando';
    if (address.toString().toLowerCase().contains('bauang')) return 'Bauang';
    if (address.toString().toLowerCase().contains('bacnotan')) return 'Bacnotan';
    if (address.toString().toLowerCase().contains('naguilian')) return 'Naguilian';
    if (address.toString().toLowerCase().contains('rosario')) return 'Rosario';
    
    return 'La Union';
  }

  static String _getCategoryFromTags(Map<String, dynamic> tags) {
    final amenity = tags['amenity'];
    final cuisine = tags['cuisine']?.toString().toLowerCase() ?? '';
    
    // Map to our categories
    if (amenity == 'cafe') return 'Cafe';
    if (amenity == 'food_court') return 'Food Park';
    if (amenity == 'fast_food') return 'Restaurant';
    
    // Cuisine-based categories
    if (cuisine.contains('seafood')) return 'Seafood';
    if (cuisine.contains('filipino') || cuisine.contains('philippine')) return 'Filipino';
    if (cuisine.contains('greek')) return 'Greek';
    if (cuisine.contains('thai')) return 'Thai';
    if (cuisine.contains('mexican')) return 'Mexican';
    if (cuisine.contains('bakery') || cuisine.contains('cake')) return 'Bakery';
    
    return 'Restaurant';
  }

  static String _capitalizeCuisine(String cuisine) {
    return cuisine.split('_').map((word) => 
      word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }

  static String? _buildAddress(Map<String, dynamic> tags) {
    List<String> addressParts = [];
    if (tags['addr:housenumber'] != null) addressParts.add(tags['addr:housenumber']);
    if (tags['addr:street'] != null) addressParts.add(tags['addr:street']);
    if (tags['addr:city'] != null) addressParts.add(tags['addr:city']);
    return addressParts.isNotEmpty ? addressParts.join(', ') : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
      'municipality': municipality,
      'category': category,
      'cuisine': cuisine,
      'address': address,
      'tags': tags,
    };
  }

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      type: json['type'],
      municipality: json['municipality'],
      category: json['category'],
      cuisine: json['cuisine'],
      address: json['address'],
      tags: json['tags'],
    );
  }

  // Helper getters for backward compatibility
  double get lat => latitude;
  double get lon => longitude;
}