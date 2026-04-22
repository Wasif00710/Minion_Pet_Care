class ServiceProviderModel {
  const ServiceProviderModel({
    required this.id,
    required this.name,
    required this.roleTitle,
    required this.imageUrl,
    required this.experienceYears,
    required this.rating,
    required this.location,
    required this.about,
    required this.specialties,
  });

  final String id;
  final String name;
  final String roleTitle;
  final String imageUrl;
  final int experienceYears;
  final double rating;
  final String location;
  final String about;
  final List<String> specialties;
}
