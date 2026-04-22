class PetModel {
  const PetModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.gender,
    required this.weight,
    required this.imageUrl,
    required this.createdAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String type;
  final String breed;
  final int age;
  final String gender;
  final double weight;
  final String imageUrl;
  final DateTime createdAt;

  String get subtitle => '$type • $breed';
  String get formattedWeight => '${weight.toStringAsFixed(weight % 1 == 0 ? 0 : 1)} kg';

  PetModel copyWith({
    String? name,
    String? type,
    String? breed,
    int? age,
    String? gender,
    double? weight,
    String? imageUrl,
  }) {
    return PetModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      type: type ?? this.type,
      breed: breed ?? this.breed,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt,
    );
  }
}
