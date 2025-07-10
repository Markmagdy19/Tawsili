import 'package:json_annotation/json_annotation.dart';

part 'child.g.dart';

@JsonSerializable()
class Child {
  final String name;
  final String schoolName;
  final String? profilePicture;

  Child({
    required this.name,
    required this.schoolName,
     this.profilePicture,
  });

  factory Child.fromJson(Map<String, dynamic> json) =>
      _$ChildFromJson(json);
  Map<String, dynamic> toJson() => _$ChildToJson(this);
}
