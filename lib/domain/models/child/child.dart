import 'package:json_annotation/json_annotation.dart';

part 'child.g.dart';

@JsonSerializable()
class Child {
  final String? name;
  @JsonKey(name: 'school_name')
  final String? schoolName;
  @JsonKey(name: 'profile_picture')
  final String? profilePicture;

  Child({
    this.name,
    this.schoolName,
    this.profilePicture,
  });

  factory Child.fromJson(Map<String, dynamic> json) =>
      _$ChildFromJson(json);
  Map<String, dynamic> toJson() => _$ChildToJson(this);
}