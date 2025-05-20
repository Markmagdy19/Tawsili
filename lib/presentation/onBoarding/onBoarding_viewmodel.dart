import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../domain/models/SliderViewObject.dart';
import '../../domain/models/Slider_objects.dart';
import '../resources/assets_manager.dart';
import '../resources/strings_manager.dart';

class OnBoardingViewModel extends StateNotifier<SliderViewObject?>
    implements OnBoardingViewModelInputs, OnBoardingViewModelOutputs {
  late final List<SliderObject> _list;
  int _currentIndex = 0;

  OnBoardingViewModel() : super(null) {
    _initialize();
  }

  void _initialize() {
    _list = _getSliderData();
    _postDataToView();
  }

  @override
  int goNext() {
    int nextIndex = ++_currentIndex;
    if (nextIndex == _list.length) {
      nextIndex = 0;
    }
    _postDataToView();
    return nextIndex;
  }

  @override
  int goPrevious() {
    int previousIndex = --_currentIndex;
    if (previousIndex == -1) {
      previousIndex = _list.length - 1;
    }
    _postDataToView();
    return previousIndex;
  }

  @override
  void onPageChanged(int index) {
    _currentIndex = index;
    _postDataToView();
  }

  void _postDataToView() {
    state = SliderViewObject(
      _list,
      _list.length,
      _currentIndex,
    );
  }

  List<SliderObject> _getSliderData() => [
    SliderObject(
      AppStrings.onBoardingTitle1.tr(),
      AppStrings.onBoardingSubTitle1.tr(),
      ImageAssets.onboardingLogo1,
    ),
    SliderObject(
      AppStrings.onBoardingTitle2.tr(),
      AppStrings.onBoardingSubTitle2.tr(),
      ImageAssets.onboardingLogo2,
    ),
    SliderObject(
      AppStrings.onBoardingTitle3.tr(),
      AppStrings.onBoardingSubTitle3.tr(),
      ImageAssets.onboardingLogo3,
    ),
    SliderObject(
      AppStrings.onBoardingTitle4.tr(),
      AppStrings.onBoardingSubTitle4.tr(),
      ImageAssets.onboardingLogo4,
    ),
  ];

  // For compatibility with the outputs interface
  @override
  Stream<SliderViewObject> get outputSliderViewObject =>
      Stream.fromFuture(Future.value(state!));

  // Not needed with StateNotifier but kept for interface compliance
  @override
  Sink get inputSliderViewObject => throw UnsupportedError('Not used with StateNotifier');

  @override
  void start() {

  }
}

// Provider definition (put this in your providers file)
final onBoardingViewModelProvider = StateNotifierProvider<OnBoardingViewModel, SliderViewObject?>(
      (ref) => OnBoardingViewModel(),
);

// Inputs/Outputs interfaces (unchanged)
abstract class OnBoardingViewModelInputs {
  void start();
  int goNext();
  int goPrevious();
  void onPageChanged(int index);
  Sink get inputSliderViewObject;
}

abstract class OnBoardingViewModelOutputs {
  Stream<SliderViewObject> get outputSliderViewObject;
}