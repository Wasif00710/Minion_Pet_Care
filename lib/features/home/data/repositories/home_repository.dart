import '../models/home_content_state.dart';
import '../sources/home_dummy_data.dart';

class HomeRepository {
  Future<HomeContentState> loadHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return getHomeDummyData();
  }
}
