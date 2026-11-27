import '../../domain/entities/profile_location.dart';

class ProfileLocationModel {
  final int id;
  final String name;
  final int? cityId;

  const ProfileLocationModel({
    required this.id,
    required this.name,
    this.cityId,
  });

  factory ProfileLocationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProfileLocationModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      cityId: (json['city_id'] as num?)?.toInt(),
    );
  }

  ProfileLocation toEntity() {
    return ProfileLocation(
      id: id,
      name: name,
      cityId: cityId,
    );
  }
}