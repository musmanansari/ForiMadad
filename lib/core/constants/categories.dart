import 'package:flutter/material.dart';

/// The 7 service categories shown on the Home screen.
///
/// [id] values are stored inside the Firestore `providers.skills` array,
/// so a provider can belong to multiple categories.
class ServiceCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<ServiceCategory> serviceCategories = <ServiceCategory>[
  ServiceCategory(
    id: 'electrician',
    name: 'Electrician',
    icon: Icons.electrical_services,
    color: Color(0xFFF59E0B),
  ),
  ServiceCategory(
    id: 'plumber',
    name: 'Plumber',
    icon: Icons.plumbing,
    color: Color(0xFF2563EB),
  ),
  ServiceCategory(
    id: 'tutor',
    name: 'Tutor',
    icon: Icons.school,
    color: Color(0xFF8B5CF6),
  ),
  ServiceCategory(
    id: 'barber',
    name: 'Barber',
    icon: Icons.content_cut,
    color: Color(0xFFEF4444),
  ),
  ServiceCategory(
    id: 'ac_technician',
    name: 'AC Technician',
    icon: Icons.ac_unit,
    color: Color(0xFF06B6D4),
  ),
  ServiceCategory(
    id: 'painter',
    name: 'Painter',
    icon: Icons.format_paint,
    color: Color(0xFFEC4899),
  ),
  ServiceCategory(
    id: 'maid_cleaner',
    name: 'Maid / Cleaner',
    icon: Icons.cleaning_services,
    color: Color(0xFF10B981),
  ),

  ServiceCategory(
    id: 'pet_service',
    name: 'Pet Service',
    icon: Icons.pets,
    color: Color(0xFFB45309),
  ),

];

/// Resolve a category by its Firestore skill id (e.g. `electrician`).
/// Returns null for unknown ids so the UI can fall back gracefully.
ServiceCategory? categoryById(String id) {
  for (final category in serviceCategories) {
    if (category.id == id) return category;
  }
  return null;
}
