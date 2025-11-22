
// import 'package:olive_stocks_flutter/features/portfolio/domains/get_single_user_response_model.dart';

import '../repositories/mood_repository_interface.dart';
import 'mood_service_interface.dart';

// lib/feature/daily_popup_2/services/mood_service.dart
class MoodService implements MoodServiceInterface {
  final MoodRepositoryInterface moodRepositoryInterface;

  // Using named parameter
  MoodService({required this.moodRepositoryInterface});

  @override
  Future createMood(String mood, String thoughts) async {
    return await moodRepositoryInterface.createMood(mood, thoughts);
  }

  @override
  Future patchSatisfaction(String moodId, String satisfaction) async{
    return await moodRepositoryInterface.patchSatisfaction(moodId, satisfaction);

  }
}