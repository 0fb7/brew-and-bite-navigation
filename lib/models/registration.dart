/// Names for the five steps of the "coffee experience" slider (1 to 5).
const List<String> experienceLevels = [
  'Beginner',
  'Casual',
  'Regular',
  'Enthusiast',
  'Barista',
];

/// One submitted rewards-club registration.
///
/// The password is deliberately not stored here: it is only checked by the
/// form and never shown again.
class Registration {
  const Registration({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.country,
    required this.experienceLevel,
  });

  final int id;
  final String fullName;
  final String email;
  final String phone;
  final String country;

  /// Slider value from 1 (Beginner) to 5 (Barista).
  final int experienceLevel;

  String get firstName => fullName.split(' ').first;

  String get experienceLabel =>
      '$experienceLevel · ${experienceLevels[experienceLevel - 1]}';
}
