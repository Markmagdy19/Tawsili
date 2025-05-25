import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../app/constants.dart';
import '../../domain/models/SliderViewObject.dart';
import '../../domain/models/Slider_objects.dart';
import '../resources/assets_manager.dart';
import '../resources/strings_manager.dart';

abstract class OnBoardingApiService {
  Future<List<SliderObject>> fetchOnBoardingData();
}

class OnBoardingApiServiceImpl implements OnBoardingApiService {
  final Dio _dio = Dio();

  @override
  Future<List<SliderObject>> fetchOnBoardingData() async {

    final response = await _dio.get('${Constants.baseUrl}/v1/onboarding');



      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((json) => SliderObject.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch packages');
      }
    }
  }




// Provider for the API service
final onBoardingApiServiceProvider = Provider<OnBoardingApiService>((ref) {
  return OnBoardingApiServiceImpl();
});

class OnBoardingViewModel extends StateNotifier<SliderViewObject?>
    implements OnBoardingViewModelInputs, OnBoardingViewModelOutputs {
  late final List<SliderObject> _list;
  int _currentIndex = 0;
  final OnBoardingApiService _apiService;

  OnBoardingViewModel(this._apiService) : super(SliderViewObject.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final apiData = await _apiService.fetchOnBoardingData();
      _list = apiData.map((String) => SliderObject(
         AppStrings.onBoardingTitle1.tr(),
        AppStrings.onBoardingSubTitle1.tr(),
         ImageAssets.onboardingLogo1,
      )).toList();

      _postDataToView();
    } catch (e) {
      state = SliderViewObject.error(e.toString());
      // Fallback to local data if API fails
      _list = _getLocalSliderData();
      _postDataToView();
    }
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

  // Local fallback data
  List<SliderObject> _getLocalSliderData() => [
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

  @override
  Stream<SliderViewObject> get outputSliderViewObject =>
      Stream.fromFuture(Future.value(state!));

  @override
  Sink get inputSliderViewObject => throw UnsupportedError('Not used with StateNotifier');

  @override
  void start() {
    // Initialization is now handled in constructor
  }
}

// Updated provider with dependency
final onBoardingViewModelProvider = StateNotifierProvider<OnBoardingViewModel, SliderViewObject?>(
      (ref) => OnBoardingViewModel(ref.read(onBoardingApiServiceProvider)),
);


// Inputs/Outputs interfaces remain the same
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