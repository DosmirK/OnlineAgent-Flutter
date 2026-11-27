class ProfileLocation {
  final int id;
  final String name;
  final int? cityId;

  const ProfileLocation({
    required this.id,
    required this.name,
    this.cityId,
  });
}