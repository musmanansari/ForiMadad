import 'package:fori_madad/core/constants/categories.dart';

/// A local service provider as stored in the `providers` collection.
///
/// Note: location is stored as plain `latitude` / `longitude` double fields
/// (simpler than GeoPoint and equally queryable for display + distance math).
class ServiceProvider {
  final String id;
  final String name;
  final String phone;
  final List<String> skills; // category ids, e.g. ['electrician', 'ac_technician']
  final String bio;
  final String profileImageUrl;
  final double rating; // static / seeded, no submission logic
  final double latitude;
  final double longitude;
  final String address;
  final String availabilityStatus; // e.g. 'Available Today'
  final String ownerName; // optional, e.g. 'Bilal Ahmed'
  final int ratingCount; // number of real user reviews
  final List<String> gallery; // direct image links
  /// Weighted score for recommendations (Bayesian average).
  /// The seeded rating counts as one vote; m = 3 means a provider needs
  /// a few reviews before its own rating outweighs the global average.
  double get recommendationScore {
    const double m = 3;
    const double globalAvg = 4.0;
    final double v = ratingCount + 1;
    return (v / (v + m)) * rating + (m / (v + m)) * globalAvg;
  }

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.phone,
    required this.skills,
    required this.bio,
    required this.profileImageUrl,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.availabilityStatus,
    this.ownerName = '',
    this.ratingCount = 0,
    this.gallery = const <String>[],
  });

  factory ServiceProvider.fromDoc(String id, Map<String, dynamic> data) {
    return ServiceProvider(
      id: id,
      name: data['name'] as String? ?? 'Unknown provider',
      phone: data['phone'] as String? ?? '',
      skills: ((data['skills'] as List?) ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(),
      bio: data['bio'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      address: data['address'] as String? ?? '',
      availabilityStatus:
          data['availabilityStatus'] as String? ?? 'Available Today',
      ownerName: (data['ownerName'] as String? ?? '').trim(),
      gallery: ((data['gallery'] as List?) ?? const <dynamic>[])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  bool hasSkill(String categoryId) => skills.contains(categoryId);

  /// Human-readable skill labels, e.g. 'Electrician • AC Technician'.
  String get skillLabels {
    final List<String> labels = skills
        .map((s) => categoryById(s)?.name ?? s)
        .where((name) => name.isNotEmpty)
        .toList();
    if (labels.isEmpty) return 'General services';
    return labels.join(' • ');
  }
}
