import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/constants.dart';
import '../../domain/models/SliderViewObject.dart';
import '../../domain/models/Slider_objects.dart';
import '../resources/assets_manager.dart';
import '../resources/color_manager.dart';
import '../resources/language/language_manager.dart';
import '../resources/language/language_notifier.dart';
import '../resources/routes_manager.dart';
import '../resources/strings_manager.dart';
import '../resources/values_manager.dart';
import 'onBoarding_viewmodel.dart';

class OnBoardingView extends ConsumerStatefulWidget {
  const OnBoardingView({super.key});

  @override
  ConsumerState<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends ConsumerState<OnBoardingView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onBoardingViewModelProvider);
    final localeNotifier = ref.read(localeProvider.notifier);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: ColorManager.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: ColorManager.white,
          elevation: AppSize.s0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: ColorManager.white,
            statusBarBrightness: Brightness.dark,
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Tawsili",
                style: Theme
                    .of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(
                  color: ColorManager.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: AppSize.s28,
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<String>(
                    value: context.locale.languageCode.toUpperCase(),
                    icon: Icon(
                        Icons.keyboard_arrow_down, color: ColorManager.black),
                    underline: const SizedBox(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        final newLocale = newValue.toLowerCase() == 'en'
                            ? localeNotifier.setLocale(context, ENGLISH_LOCAL)

                          : localeNotifier.setLocale(context, ARABIC_LOCAL);
                      ;
                    }
                    },
                    items: <String>['EN', 'AR']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: Theme
                              .of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                            color: ColorManager.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                          context, Routes.loginRoute);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.square(3.0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      AppStrings.skip.tr(),
                      style: Theme
                          .of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(
                        color: ColorManager.black,
                      ),
                    ),
                  ),
                ],              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: AppSize.s20),
              Expanded(
                child: _buildBody(state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(SliderViewObject state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.error ?? 'Error loading onboarding data'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.refresh(onBoardingViewModelProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.sliderObjects == null || state.sliderObjects!.isEmpty) {
      return Center(
        child: Text(AppStrings.noOnboardingData.tr()),
      );
    }

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: state.numOfSlides,
            onPageChanged: (index) {
              ref.read(onBoardingViewModelProvider.notifier).onPageChanged(
                  index);
            },
            itemBuilder: (context, index) {
              if (index < 0 || index >= state.sliderObjects!.length) {
                return Center(child: Text(AppStrings.errorLoadingSlide.tr()));
              }
              return OnBoardingPage(state.sliderObjects![index]);
            },
          ),
        ),
        _BottomNavigation(
          pageController: _pageController,
          sliderViewObject: state,
        ),
      ],
    );
  }
}

class _BottomNavigation extends ConsumerWidget {
  final PageController pageController;
  final SliderViewObject sliderViewObject;

  const _BottomNavigation({
    required this.pageController,
    required this.sliderViewObject,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(onBoardingViewModelProvider.notifier);
    final bool isLastSlide =
        sliderViewObject.currentIndex ==
            (sliderViewObject.numOfSlides ?? 0) - 1;

    return Container(
      color: ColorManager.white,
      padding: const EdgeInsets.symmetric(
        vertical: AppPadding.p16,
        horizontal: AppPadding.p24,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left placeholder (to balance the layout)
          const SizedBox(width: AppSize.s40), // Same width as the arrow button

          // Dot indicators - now properly constrained
          Flexible(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;
                final dotCount = sliderViewObject.numOfSlides ?? 1;
                final maxDotWidth = (maxWidth / dotCount).clamp(8.0, 32.0);

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    dotCount,
                        (index) {
                      final isActive = index == sliderViewObject.currentIndex;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? maxDotWidth : 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isActive
                              ? ColorManager.blue
                              : ColorManager.lightBlue.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(
                              isActive ? 6 : 12),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // Right button (arrow or finish)
          isLastSlide
              ? _buildFinishButton(context)
              : _buildArrowButton(
            context,
            icon: ImageAssets.rightArrowIc,
            onTap: () {
              pageController.animateToPage(
                viewModel.goNext(),
                duration: const Duration(
                    milliseconds: Constants.sliderAnimationTime),
                curve: Curves.easeInOut,
              );
            },
          ),
        ],
      ),
    );
  }


  Widget _buildArrowButton(BuildContext context,
      {required String icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSize.s30),
      child: Container(
        padding: const EdgeInsets.all(AppPadding.p10),
        decoration: BoxDecoration(
          color: ColorManager.blue.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: ColorManager.blue),
        ),
        child: SvgPicture.asset(
          icon,
          width: AppSize.s20,
          height: AppSize.s20,
          colorFilter: ColorFilter.mode(ColorManager.blue, BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _buildFinishButton(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      },
      borderRadius: BorderRadius.circular(AppSize.s14),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppPadding.p20,
          vertical: AppPadding.p10,
        ),
        decoration: BoxDecoration(
          color: ColorManager.blue,
          borderRadius: BorderRadius.circular(AppSize.s14),
        ),
        child: Text(
          AppStrings.finish,
          style: Theme
              .of(context)
              .textTheme
              .labelLarge
              ?.copyWith(
            color: ColorManager.white,
            fontWeight: FontWeight.bold,
          ),
        ).tr(),
      ),
    );
  }
}

class OnBoardingPage extends StatelessWidget {
  final SliderObject _sliderObject;

  const OnBoardingPage(this._sliderObject, {super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppPadding.p16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery
              .of(context)
              .size
              .height -
              Scaffold
                  .of(context)
                  .appBarMaxHeight! -
              MediaQuery
                  .of(context)
                  .padding
                  .top -
              100, // Adjust for bottom navigation
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSize.s30),
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery
                    .of(context)
                    .size
                    .height * 0.4,
              ),
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorManager.lightBlue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppSize.s12),
              ),
              child: _getImageWidget(_sliderObject.image, context),
            ),
            const SizedBox(height: AppSize.s32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppPadding.p8),
              child: Text(
                _sliderObject.title,
                textAlign: TextAlign.center,
                style: Theme
                    .of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(
                  fontSize: AppSize.s24,
                  fontWeight: FontWeight.bold,
                  color: ColorManager.black,
                ),
              ),
            ),
            const SizedBox(height: AppSize.s16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppPadding.p8),
              child: Text(
                _sliderObject.subTitle,
                textAlign: TextAlign.center,
                style: Theme
                    .of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                  fontSize: AppSize.s16,
                  color: ColorManager.black,
                ),
              ),
            ),
            const SizedBox(height: AppSize.s32),
          ],
        ),
      ),
    );
  }

  Widget _getImageWidget(String imagePath, BuildContext context) {
    if (imagePath.toLowerCase().startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox.shrink();
        },
      );
    } else if (imagePath.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        imagePath,
        fit: BoxFit.contain,
      );
    } else if (imagePath.isNotEmpty) {
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox.shrink();
        },
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}