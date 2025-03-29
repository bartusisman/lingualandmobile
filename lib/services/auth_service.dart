import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://lingualandbackend-development.up.railway.app/auth'));  // this ia an attribute of the class

  Future<Response> registerUser(String username, int age, String parentEmail, String password, String user_type) async {
    try {
      Response response = await _dio.post('/register', data: {
        "username": username,
        "age": age,
        "parent_email": parentEmail,
        "password": password,
        "user_type": user_type,
      });
      return response;
    } catch (e) {
      return Future.error("Registration failed: $e");
    }
  }


  Future<String?> loginUser(String username, String password) async {
    try {
      Response response = await _dio.post('/login', data: {
        "username": username,
        "password": password
      });
      if(response.statusCode == 200){
        String token = response.data['jwt'];
        await _saveToken(token);
        return token;
      }
      else {
        return null;
      }
    } catch (e) {
      print("Login failed: $e");
      return null;
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }


  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    //TODO: send a request to the backend for logout.
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
    print("Token saved: $token");
  }
}
