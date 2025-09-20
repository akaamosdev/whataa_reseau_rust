import '../api/function_api.dart';
import '../models/api_response.dart';

class AuthService {
  Future<Map<String, dynamic>> loginUser(
    String username,
    String password) async {
    Map<String, dynamic> user;

    ApiResponse resp = await loginApi(username, password);

    if (resp.data != null) {
      user = resp.data as Map<String, dynamic>;
    } else {
      user = {};
    }
   

    return user;
  }
}
