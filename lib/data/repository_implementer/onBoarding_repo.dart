import '../../domain/models/Slider_objects.dart';
import '../data_source/api_client.dart';

abstract class OnBoardingRepository {
  Future<List<SliderObject>> getOnBoardingData();
}

class OnBoardingRepositoryImpl implements OnBoardingRepository {
  final ApiClient apiClient;

  OnBoardingRepositoryImpl(this.apiClient);

  @override
  Future<List<SliderObject>> getOnBoardingData() async {
    try {
      final response = await apiClient.get('/onboarding');
      return (response.data as List)
          .map((json) => SliderObject.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load onboarding data');
    }
  }
}