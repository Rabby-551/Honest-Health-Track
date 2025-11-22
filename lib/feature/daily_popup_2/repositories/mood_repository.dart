

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import 'mood_repository_interface.dart';

class MoodRepository implements MoodRepositoryInterface {
  final ApiClient apiClient;

  final SharedPreferences sharedPreferences;

  MoodRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future createMood(String mood, String thoughts) async {
    return await apiClient.postData(Urls.postCreateMood, {
      'mood': mood,
      'thoughts': thoughts,
    });
  }

  @override
  Future patchSatisfaction(String moodId, String satisfaction) async {
    return await apiClient.patchData(Urls.patchSatisfaction(moodId),{
      'satisfaction' : satisfaction,
    } );

  }




}