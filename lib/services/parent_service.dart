import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ParentService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    headers: {"Content-Type": "application/json"},
  ));

  /// Sends a parenthood request to the backend.
  ///
  /// Request Body: { "child_name": "childUsername" }
  ///
  /// Response on success:
  /// {
  ///   "message": "Request sent successfully"
  /// }
  Future<void> sendParenthoodRequest(String childName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) throw Exception("No authentication token found.");

      await _dio.post(
        '/auth/create-parenthood-request',
        data: {'child_name': childName},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
    } catch (e) {
      print('Error sending parenthood request: $e');
    }
  }

  /// Fetches pending parenthood requests sent to the logged-in child.
  ///
  /// Response on success:
  /// [
  ///   {
  ///     "parent": "parentUsername",
  ///     "child": "childUsername",
  ///     "status": "pending"
  ///   },
  ///   ...
  /// ]
  Future<List<Map<String, dynamic>>?> getPendingRequestsAsChild() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) throw Exception("No authentication token found.");

      final response = await _dio.get(
        '/auth/get-pending-parenthood-requests-by-child-name',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching pending requests: $e');
      return null;
    }
  }

  /// Fetches parenthood requests made by the logged-in parent.
  ///
  /// Response on success:
  /// [
  ///   {
  ///     "parent": "parentUsername",
  ///     "child": "childUsername",
  ///     "status": "pending"
  ///   },
  ///   ...
  /// ]
  Future<List<Map<String, dynamic>>?> getRequestsByParent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) throw Exception("No authentication token found.");

      final response = await _dio.get(
        '/auth/get-parenthood-requests-by-parent-name',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching requests by parent: $e');
      return null;
    }
  }

  /// Fetches children currently being monitored by the logged-in parent.
  ///
  /// Response on success:
  /// [
  ///   {
  ///     "child": "childUsername",
  ///     "child_age": 10,
  ///     "child_language_level": "Beginner",
  ///     "child_current_module": "Module 1",
  ///     "child_points": 150,
  ///     "status": "under monitoring"
  ///   },
  ///   ...
  /// ]
  Future<List<Map<String, dynamic>>?> getChildrenUnderMonitoring() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) throw Exception("No authentication token found.");

      final response = await _dio.get(
        '/auth/get-children-under-monitoring-by-parent-name',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Error fetching children under monitoring: $e');
      return null;
    }
  }

  /// Approves a parenthood request as a child.
  ///
  /// Request Body: { "parent_name": "parentUsername" }
  ///
  /// Response on success:
  /// {
  ///   "message": "Request approved successfully"
  /// }
  Future<void> approveRequestAsChild(String parentName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) throw Exception("No authentication token found.");

      await _dio.post(
        '/auth/approve-request-as-child',
        data: {'parent_name': parentName},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
    } catch (e) {
      print('Error approving request as child: $e');
    }
  }
}
