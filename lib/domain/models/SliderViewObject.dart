import 'Slider_objects.dart';
import 'package:json_annotation/json_annotation.dart';
part 'SliderViewObject.g.dart';

@JsonSerializable()
class SliderViewObject {
 final List<SliderObject>? sliderObjects;
 final int? numOfSlides;
 final int? currentIndex;
 final String? error;
 final bool isLoading;

 SliderViewObject(
     this.sliderObjects,
     this.numOfSlides,
     this.currentIndex,
     ) : error = null, isLoading = false;

 SliderViewObject.loading()
     : sliderObjects = null,
      numOfSlides = null,
      currentIndex = null,
      error = null,
      isLoading = true;

 SliderViewObject.error(this.error)
     : sliderObjects = null,
      numOfSlides = null,
      currentIndex = null,
      isLoading = false;

 bool get hasError => error != null;





  // Factory constructor for creating a new SliderViewObject instance from a JSON map
  factory SliderViewObject.fromJson(Map<String, dynamic> json) =>
      _$SliderViewObjectFromJson(json);

  // Method to convert this instance to a JSON map
  Map<String, dynamic> toJson() => _$SliderViewObjectToJson(this);
}
