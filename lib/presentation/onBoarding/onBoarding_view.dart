import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/app_preference.dart';
import '../../app/constants.dart';
import '../../domain/models/SliderViewObject.dart';
import '../../domain/models/Slider_objects.dart';
import '../resources/assets_manager.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import '../resources/strings_manager.dart';
import '../resources/values_manager.dart';
import 'onBoarding_viewmodel.dart';


final onBoardingViewModelProvider = StateNotifierProvider.autoDispose<OnBoardingViewModel, SliderViewObject?>(
      (ref) => OnBoardingViewModel(),
);

class OnBoardingView extends ConsumerStatefulWidget {
  const OnBoardingView({Key? key}) : super(key: key);

  @override
  ConsumerState<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends ConsumerState<OnBoardingView> {
  final PageController _pageController = PageController();
  bool _initialized = false;
  bool _errorOccurred = false;

  @override
  void initState() {
    super.initState();
    // Using addPostFrameCallback to ensure widget is mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    try {
      final sharedPrefs = await ref.read(sharedPreferencesProvider.future);
      final appPreferences = AppPreferences(sharedPrefs);
      await appPreferences.setOnBoardingScreenViewed();

      ref.read(onBoardingViewModelProvider.notifier).start();

      if (mounted) {
        setState(() {
          _initialized = true;
          _errorOccurred = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorOccurred = true);
      }
      debugPrint('OnBoarding initialization error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_errorOccurred) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppStrings.onBoardingError.tr()),
              ElevatedButton(
                onPressed: _initialize,
                child: Text(AppStrings.retry.tr()),
              ),
            ],
          ),
        ),
      );
    }

    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final sliderViewObject = ref.watch(onBoardingViewModelProvider);

    return _getContentWidget(sliderViewObject);
  }

  Widget _getContentWidget(SliderViewObject? sliderViewObject) {
    if (sliderViewObject == null) {
      return Container();
    }

    return Scaffold(
      backgroundColor: ColorManager.white,
      appBar: AppBar(
        backgroundColor: ColorManager.white,
        elevation: AppSize.s0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: ColorManager.white,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: sliderViewObject.numOfSlides,
        onPageChanged: (index) {
          ref.read(onBoardingViewModelProvider.notifier).onPageChanged(index);
        },
        itemBuilder: (context, index) {
          return OnBoardingPage(sliderViewObject.sliderObject[index]);
        },
      ),
      bottomSheet: Container(
        color: ColorManager.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, Routes.loginRoute);
                },
                child: Text(
                  AppStrings.skip,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.end,
                ).tr(),
              ),
            ),
            _getBottomSheetWidget(sliderViewObject),
          ],
        ),
      ),
    );
  }

  Widget _getBottomSheetWidget(SliderViewObject sliderViewObject) {
    final viewModel = ref.read(onBoardingViewModelProvider.notifier);

    return Container(
      color: ColorManager.primary,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left arrow
          Padding(
            padding: const EdgeInsets.all(AppPadding.p14),
            child: GestureDetector(
              child: SizedBox(
                width: AppSize.s20,
                height: AppSize.s20,
                child: SvgPicture.asset(ImageAssets.leftArrowIc),
              ),
              onTap: () {
                _pageController.animateToPage(
                  viewModel.goPrevious(),
                  duration: const Duration(milliseconds: Constants.sliderAnimationTime),
                  curve: Curves.bounceInOut,
                );
              },
            ),
          ),
          // Circle indicators
          Row(
            children: [
              for (int i = 0; i < sliderViewObject.numOfSlides; i++)
                Padding(
                  padding: const EdgeInsets.all(AppPadding.p8),
                  child: _getProperCircle(i, sliderViewObject.currentIndex),
                ),
            ],
          ),
          // Right arrow
          Padding(
            padding: const EdgeInsets.all(AppPadding.p14),
            child: GestureDetector(
              child: SizedBox(
                width: AppSize.s20,
                height: AppSize.s20,
                child: SvgPicture.asset(ImageAssets.rightArrowIc),
              ),
              onTap: () {
                _pageController.animateToPage(
                  viewModel.goNext(),
                  duration: const Duration(milliseconds: Constants.sliderAnimationTime),
                  curve: Curves.bounceInOut,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _getProperCircle(int index, int currentIndex) {
    if (index == currentIndex) {
      return SvgPicture.asset(ImageAssets.hollowCircleIc);
    } else {
      return SvgPicture.asset(ImageAssets.solidCircleIc);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnBoardingPage extends StatelessWidget {
  final SliderObject _sliderObject;

  const OnBoardingPage(this._sliderObject, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: IntrinsicHeight(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: AppSize.s40),
              Padding(
                padding: const EdgeInsets.all(AppPadding.p8),
                child: Text(
                  _sliderObject.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppPadding.p8),
                child: Text(
                  _sliderObject.subTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: AppSize.s40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppPadding.p16),
                child: SvgPicture.asset(
                  _sliderObject.image,
                  fit: BoxFit.contain,
                  height: MediaQuery.of(context).size.height * 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}