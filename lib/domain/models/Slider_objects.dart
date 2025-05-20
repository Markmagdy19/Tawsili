import 'package:json_annotation/json_annotation.dart';

part 'Slider_objects.g.dart';

@JsonSerializable()
class SliderObject {
  String title;
  String subTitle;
  String image;

  SliderObject(this.title, this.subTitle, this.image);

  // Factory constructor for creating a new SliderObject instance from a JSON map
  factory SliderObject.fromJson(Map<String, dynamic> json) =>
      _$SliderObjectFromJson(json);

  // Method to convert this instance to a JSON map
  Map<String, dynamic> toJson() => _$SliderObjectToJson(this);
}
