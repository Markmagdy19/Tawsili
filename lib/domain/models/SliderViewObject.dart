import 'Slider_objects.dart';
import 'package:json_annotation/json_annotation.dart';
part 'SliderViewObject.g.dart';

@JsonSerializable()
class SliderViewObject {
 final List<SliderObject> sliderObject;
  int numOfSlides;
  int currentIndex;

  SliderViewObject(this.sliderObject, this.numOfSlides, this.currentIndex);

  // Factory constructor for creating a new SliderViewObject instance from a JSON map
  factory SliderViewObject.fromJson(Map<String, dynamic> json) =>
      _$SliderViewObjectFromJson(json);

  // Method to convert this instance to a JSON map
  Map<String, dynamic> toJson() => _$SliderViewObjectToJson(this);
}