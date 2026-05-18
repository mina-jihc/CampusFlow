class College {
  const College({
    required this.id,
    required this.name,
    required this.logo,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final String logo;
  final bool isAvailable;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'logo': logo,
      'isAvailable': isAvailable,
    };
  }

  factory College.fromMap(Map<String, dynamic> map) {
    return College(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      logo: map['logo'] as String? ?? '',
      isAvailable: map['isAvailable'] as bool? ?? false,
    );
  }
}
