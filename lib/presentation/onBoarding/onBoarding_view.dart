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

    return PopScope( // Use PopScope for newer Flutter versions (Flutter 3.16+)
      canPop: false, // Prevent default back navigation
      onPopInvoked: (didPop) {
        if (!didPop) {
          // If the pop gesture was not handled by other means, close the app
          SystemNavigator.pop();
        }
      },
      child: Scaffold( // PopScope's child should be the Scaffold
        backgroundColor: ColorManager.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: ColorManager.white,
          elevation: AppSize.s0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: ColorManager.white,
            statusBarBrightness: Brightness.dark,
          ),
        ),
        body: _buildBody(state),
      ), // Closing parenthesis for Scaffold
    ); // Closing parenthesis for PopScope
  }

  Widget _buildBody(SliderViewObject state) {
    // Debugging prints to understand the state flow
    print('OnBoardingView: isLoading: ${state.isLoading}');
    print('OnBoardingView: hasError: ${state.hasError}, error: ${state.error}');
    print('OnBoardingView: numOfSlides: ${state.numOfSlides}');
    print('OnBoardingView: sliderObjects length: ${state.sliderObjects?.length}');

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

    // Ensure sliderObjects is not null before accessing
    if (state.sliderObjects == null || state.sliderObjects!.isEmpty) {
      print('OnBoardingView: No onboarding data available. Displaying fallback.');
      return Center(
        child: Text(AppStrings.noOnboardingData.tr()), // Use a localized string for no data
      );
    }

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: state.numOfSlides,
            onPageChanged: (index) {
              ref.read(onBoardingViewModelProvider.notifier).onPageChanged(index);
            },
            itemBuilder: (context, index) {
              // Ensure the index is within bounds before accessing sliderObjects
              if (index < 0 || index >= state.sliderObjects!.length) {
                print('OnBoardingView: Index out of bounds: $index. Total slides: ${state.sliderObjects!.length}');
                return Center(child: Text(AppStrings.errorLoadingSlide.tr())); // Handle out of bounds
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
    final bool isLastSlide = sliderViewObject.currentIndex == sliderViewObject.numOfSlides! - 1;
    final bool isFirstSlide = sliderViewObject.currentIndex == 0; // New condition for first slide

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: ColorManager.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left arrow button (disabled/hidden on first slide)
              isFirstSlide
                  ? const SizedBox(width: 40, height: 40) // Placeholder for alignment
                  : _buildArrowButton(
                context,
                icon: ImageAssets.leftArrowIc,
                onTap: () {
                  pageController.animateToPage(
                    viewModel.goPrevious(),
                    duration: const Duration(milliseconds: Constants.sliderAnimationTime),
                    curve: Curves.easeInOut,
                  );
                },
              ),
              // Page indicators
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  sliderViewObject.numOfSlides!,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == sliderViewObject.currentIndex
                          ? ColorManager.black
                          : ColorManager.grey,
                    ),
                  ),
                ),
              ),
              // Right arrow button / Finish button
              isLastSlide
                  ? _buildFinishButton(context)
                  : _buildArrowButton( // Right arrow is always enabled unless it's the last slide
                context,
                icon: ImageAssets.rightArrowIc,
                onTap: () {
                  pageController.animateToPage(
                    viewModel.goNext(),
                    duration: const Duration(milliseconds: Constants.sliderAnimationTime),
                    curve: Curves.easeInOut,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArrowButton(BuildContext context,
      {required String icon, required VoidCallback onTap}) {
    // Add a check to ensure the icon path is not empty
    if (icon.isEmpty) {
      // Return an empty SizedBox or a placeholder if the icon path is empty
      return const SizedBox(width: 40, height: 40); // Adjust size as needed
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ColorManager.error.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: ColorManager.error),
        ),
        child: SvgPicture.asset(
          icon,
          width: 20,
          height: 20,
          colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _buildFinishButton(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      },
      borderRadius: BorderRadius.circular(AppSize.s14), // Use a rounded corner for the button
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppPadding.p20, vertical: AppPadding.p10),
        decoration: BoxDecoration(
          color: ColorManager.blue, // Use a primary color for the finish button
          borderRadius: BorderRadius.circular(AppSize.s14),
        ),
        child: Text(
          AppStrings.finish, // "Finish" text
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
    // Debugging print for subtitle
    print('OnBoardingPage: Subtitle content: "${_sliderObject.subTitle}"');

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            Text(
              _sliderObject.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _sliderObject.subTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              child: _sliderObject.image.toLowerCase().startsWith('http')
                  ? Image.network(
                _sliderObject.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback for network image loading errors
                  return const SizedBox.shrink();
                },
              )
                  : (_sliderObject.image.isNotEmpty // Check if local asset path is not empty
                  ? (_sliderObject.image.toLowerCase().endsWith('.svg') // Check if it's an SVG
                  ? SvgPicture.asset(
                _sliderObject.image,
                fit: BoxFit.contain,
              )
                  : Image.asset( // Assume it's a PNG or other image format
                _sliderObject.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback for local image loading errors (e.g., if path is wrong or file corrupted)
                  return const SizedBox.shrink();
                },
              ))
                  : const SizedBox.shrink() // Fallback if local asset path is empty, show nothing
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
