import 'package:dio/dio.dart';
import '../models/experience_model.dart';

class ApiService {
  static const _url = "https://staging.chamberofsecrets.8club.co/v1/experiences?active=true";

  static Future<List<ExperienceModel>> fetchExperiences() async {
    final resp = await Dio().get(_url);
    final list = resp.data?['data']?['experiences'] as List<dynamic>? ?? [];
    return list.map((e) => ExperienceModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
