import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/experience_model.dart';
import 'services/api_service.dart';

// Async provider to fetch experiences
final experiencesProvider = FutureProvider<List<ExperienceModel>>((ref) async {
  return ApiService.fetchExperiences();
});

// Selected ids provider (state)
final selectedIdsProvider = StateProvider<List<int>>((ref) => []);

// Text fields: experience description (selection screen)
final selectionTextProvider = StateProvider<String>((ref) => '');

// Question answer text
final questionAnswerProvider = StateProvider<String>((ref) => '');
