import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ApiService {
  // ============ BASE URLs ============
  static const String authBaseUrl = 'http://192.168.137.1:5001';
  static const String uploadBaseUrl = 'http://192.168.137.1:5002';
  static const String routineBaseUrl = 'http://192.168.137.1:5004';
  static const String productBaseUrl = 'http://192.168.137.1:5003';
  // ============ REGISTER ============
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': username, // 👈 الباك بيستخدم name مش username
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'error': data['detail'] ?? 'Unknown error'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ VERIFY EMAIL ============
  static Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String code,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/verify-email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access_token']);

        // 👈 نجيب بيانات المستخدم ونحفظها
        await _saveUserData();

        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['detail'] ?? 'Verification failed',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ LOGIN ============
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access_token']);

        // 👈 نجيب بيانات المستخدم ونحفظها
        await _saveUserData();

        return {'success': true, 'data': data};
      } else {
        if (response.statusCode == 403 &&
            data['code'] == 'email_not_verified') {
          return {
            'success': false,
            'error': data['detail'],
            'code': 'email_not_verified',
          };
        }
        return {'success': false, 'error': data['detail'] ?? 'Unknown error'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ GOOGLE LOGIN / REGISTER ============
  static Future<Map<String, dynamic>> googleLogin(String idToken) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', data['access_token']);
        await _saveUserData();
        return {
          'success': true,
          'data': data,
          'is_new_user': data['is_new_user'] == true,
        };
      }
      return {
        'success': false,
        'error': data['detail'] ?? 'Google sign-in failed',
      };
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ GET PROFILE ============
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token found. Please login.'};
      }

      final response = await http.get(
        Uri.parse('$authBaseUrl/auth/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'error': data['detail'] ?? 'Unknown error'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ LOGOUT ============
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('user_id');
    await prefs.remove('username');
    await prefs.remove('user_email');
  }

  // ============ ONBOARDING ============
  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
  }

  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_seen_onboarding') ?? false;
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token') != null;
  }

  // ============ FORGOT PASSWORD ============
  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': data['detail'] ?? 'Failed'};
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ VERIFY RESET CODE ============
  static Future<Map<String, dynamic>> verifyResetCode({
    required String email,
    required String code,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/verify-reset-code'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': code}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data}; // بيرجع reset_token
      }
      return {
        'success': false,
        'error': data['detail'] ?? 'Verification failed',
      };
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ RESET PASSWORD ============
  static Future<Map<String, dynamic>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'reset_token': resetToken,
          'new_password': newPassword,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': data['detail'] ?? 'Failed'};
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ RESEND CODE ============
  static Future<Map<String, dynamic>> resendCode({
    required String email,
    String purpose = 'verify_email',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$authBaseUrl/auth/resend-code'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'purpose': purpose}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      }
      // لو رجع 429 (too many requests)
      return {
        'success': false,
        'error': data['detail'] ?? 'Failed',
        'retry_after': data['retry_after'],
      };
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ ANALYZE SKIN (UPLOAD SERVICE) ============
  static Future<Map<String, dynamic>> analyzeSkin(File image) async {
    // 👇 بداية القياس
    final stopwatch = Stopwatch()..start();
    print('⏱️ [Analyze] Started at: ${DateTime.now()}');

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$uploadBaseUrl/upload/analyze'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      // 👇 قياس وقت الـ send
      final sendStart = Stopwatch()..start();
      var streamedResponse = await request.send();
      sendStart.stop();
      print(
        '⏱️ [Analyze] Upload+wait took: ${sendStart.elapsedMilliseconds}ms',
      );

      // 👇 قياس وقت الـ response parsing
      final responseStart = Stopwatch()..start();
      var response = await http.Response.fromStream(streamedResponse);
      responseStart.stop();
      print(
        '⏱️ [Analyze] Response parse took: ${responseStart.elapsedMilliseconds}ms',
      );

      final data = jsonDecode(response.body);

      // 👇 النهاية
      stopwatch.stop();
      print('⏱️ [Analyze] TOTAL TIME: ${stopwatch.elapsedMilliseconds}ms');
      print('⏱️ [Analyze] Status code: ${response.statusCode}');
      print('⏱️ [Analyze] Response body: ${response.body}');

      if (response.statusCode == 201) {
        return {'success': true, 'data': data};
      } else if (response.statusCode == 422) {
        return {
          'success': false,
          'error': data['detail'] ?? 'Quality check failed',
          'code': data['code'],
        };
      } else if (response.statusCode == 502) {
        return {'success': false, 'error': data['detail'] ?? 'Analysis failed'};
      } else {
        return {'success': false, 'error': data['detail'] ?? 'Analysis failed'};
      }
    } catch (e) {
      stopwatch.stop();
      print('⏱️ [Analyze] ERROR after: ${stopwatch.elapsedMilliseconds}ms');
      print('⏱️ [Analyze] Error: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ GET USERNAME ============
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  static Future<void> _saveUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('$authBaseUrl/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final user = jsonDecode(response.body);
        await prefs.setInt('user_id', user['id'] ?? 0);
        await prefs.setString('username', user['name'] ?? '');
        await prefs.setString('user_email', user['email'] ?? '');
      }
    } catch (_) {
      // تجاهل الخطأ — البيانات هتتجاب من getProfile لاحقاً
    }
  }

  // ============ QUESTIONS SEEN ============
  static Future<void> setQuestionsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_questions', true);
  }

  static Future<bool> hasSeenQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_seen_questions') ?? false;
  }

  // ============ GENERATE ROUTINE ============
  static Future<Map<String, dynamic>> generateRoutine({
    required String skinType,
    required List<String> concerns,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      final response = await http.post(
        Uri.parse('$routineBaseUrl/routines/generate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'skinType': skinType, // 'oily', 'dry', 'combination', 'normal'
          'concerns': concerns, // ['acne', 'blackheads', 'dark_spots', ...]
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to generate routine',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ CHECK QUALITY ============
  static Future<Map<String, dynamic>> checkQuality(File image) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$uploadBaseUrl/upload/check'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else if (response.statusCode == 422) {
        return {
          'success': false,
          'error': data['detail'] ?? 'Quality check failed',
          'code': data['code'],
        };
      } else {
        return {
          'success': false,
          'error': data['detail'] ?? 'Quality check failed',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ GET ROUTINE ============
  static Future<Map<String, dynamic>> getRoutine({
    String period = 'morning',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      final response = await http.get(
        Uri.parse('$routineBaseUrl/routines/me?period=$period'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      // 👇 ضيفي السطر ده
      print('🔍 [getRoutine] Status: ${response.statusCode}');
      print('🔍 [getRoutine] Response: $data');

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get routine',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ COMPLETE STEP ============
  static Future<Map<String, dynamic>> completeStep(
    int stepId, {
    bool completed = true,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      final response = await http.patch(
        Uri.parse('$routineBaseUrl/routines/steps/$stepId/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'completed': completed}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to complete step',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ SAVE ROUTINE ============
  static Future<Map<String, dynamic>> saveRoutine() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      final response = await http.post(
        Uri.parse('$routineBaseUrl/routines/save'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to save routine',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getProducts({
    String? skinType,
    List<int>? ids,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      String query = '';
      if (ids != null && ids.isNotEmpty) {
        query = '?ids=${ids.join(',')}';
      } else if (skinType != null) {
        query = '?skinType=$skinType';
      }

      final response = await http.get(
        Uri.parse('$productBaseUrl/products$query'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get products',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // ============ GET PRODUCT DETAILS ============
  static Future<Map<String, dynamic>> getProductDetails(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null) {
        return {'success': false, 'error': 'No token. Please login.'};
      }

      final response = await http.get(
        Uri.parse('$productBaseUrl/products/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Failed to get product details',
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }
}
