
// import '../../portfolio/domains/get_single_user_response_model.dart';

abstract class MoodRepositoryInterface{

  Future<dynamic> createMood( String mood ,  String thoughts);
  Future<dynamic> patchSatisfaction(String moodId, String satisfaction);
}
