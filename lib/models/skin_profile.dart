
class SkinProfile {
  final String skinType;
  final List<String> concerns;

  const SkinProfile({
    required this.skinType,
    required this.concerns,
  });

  factory SkinProfile.fromMap(Map<String, dynamic> map) {
    return SkinProfile(
      skinType: map['skinType'] as String? ?? '',
      concerns: List<String>.from(
        map['concerns'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skinType': skinType,
      'concerns': concerns,
    };
  }
}
