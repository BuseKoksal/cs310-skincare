class UserProfile {
  final String uid;
  final String name;
  final int age;
  final String email;
  final String skinType;
  final List<String> concerns;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.age,
    required this.email,
    this.skinType = 'Not set',
    this.concerns = const [],
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      uid: uid,
      name: map['name'] ?? '',
      age: (map['age'] is int) ? map['age'] : int.tryParse('${map['age']}') ?? 0,
      email: map['email'] ?? '',
      skinType: map['skinType'] ?? 'Not set',
      concerns: List<String>.from(map['concerns'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'email': email,
      'skinType': skinType,
      'concerns': concerns,
    };
  }
}