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

class OnBoardingView extends ConsumerStatefulWidget {
  const OnBoardingView({super.key});

  @override
  ConsumerState<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends ConsumerState<OnBoardingView> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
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
    } catch (e) {
      debugPrint('OnBoarding initialization error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onBoardingViewModelProvider);

    return Scaffold(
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
      body: SafeArea(
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(SliderViewObject? state) {
    if (state == null || state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(AppStrings.onBoardingError.tr()),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.refresh(onBoardingViewModelProvider),
              child: Text(AppStrings.retry.tr()),
            ),
          ],
        ),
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20, top: 12),
            child: TextButton(
              onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  Routes.HomeRoute
              ),
              child: Text(
                AppStrings.skip,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: ColorManager.error,
                  fontWeight: FontWeight.bold,
                ),
              ).tr(),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          color: ColorManager.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildArrowButton(
                context,
                icon: ImageAssets.leftArrowIc,
                onTap: () {
                  pageController.animateToPage(
                    viewModel.goPrevious(),
                    duration: const Duration(
                        milliseconds: Constants.sliderAnimationTime
                    ),
                    curve: Curves.easeInOut,
                  );
                },
              ),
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
              _buildArrowButton(
                context,
                icon: ImageAssets.rightArrowIc,
                onTap: () {
                  pageController.animateToPage(
                    viewModel.goNext(),
                    duration: const Duration(
                        milliseconds: Constants.sliderAnimationTime
                    ),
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

  Widget _buildArrowButton(BuildContext context, {
    required String icon,
    required VoidCallback onTap,
  }) {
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
          colorFilter: const ColorFilter.mode(
            Colors.black,
            BlendMode.srcIn,
          ),
        ),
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
              child: _sliderObject.image.startsWith('http')
                  ? Image.network(
                _sliderObject.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    SvgPicture.asset(ImageAssets.onboardingLogo1),
              )
                  : SvgPicture.asset(
                _sliderObject.image,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}