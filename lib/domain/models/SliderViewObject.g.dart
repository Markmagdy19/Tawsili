// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SliderViewObject.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SliderViewObject _$SliderViewObjectFromJson(Map<String, dynamic> json) =>
    SliderViewObject(
      (json['sliderObjects'] as List<dynamic>?)
          ?.map((e) => SliderObject.fromJson(e as Map<String, dynamic>))
          .toList(),
      (json['numOfSlides'] as num?)?.toInt(),
      (json['currentIndex'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SliderViewObjectToJson(SliderViewObject instance) =>
    <String, dynamic>{
      'sliderObjects': instance.sliderObjects,
      'numOfSlides': instance.numOfSlides,
      'currentIndex': instance.currentIndex,
    };
