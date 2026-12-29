import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glow_skin/shared/config/app_config.dart';

/// نوع الخطأ، عشان كل شاشة تعرض الرسالة الصح
enum ApiErrorType {
  /// مفيش اتصال بالسيرفر (مفيش نت، أو IP غلط، أو السيرفر واقف)
  network,

  /// السيرفر ما ردش في الوقت المحدد
  timeout,

  /// 401: الجلسة انتهت أو الـ token غلط → بنرجع Login
  unauthorized,

  /// 400 / 403 / 404 / 409 / 422 / 429: الطلب نفسه مرفوض (السبب في message و code)
  rejected,

  /// 5xx: مشكلة في السيرفر
  server,
}

class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    this.data,
    this.errorType,
    this.message,
  });

  final int statusCode;
  final dynamic data;
  final ApiErrorType? errorType;
  final String? message;

  bool get ok => errorType == null;

  /// كود الخطأ من السيرفر لو موجود (مثلًا no_face أو email_not_verified)
  String? get code => data is Map ? data['code'] as String? : null;

  /// رسالة مفهومة للمستخدمة (مش نص الـ exception)
  String? get userMessage {
    final ar = (ApiClient.currentLanguage?.call() ?? 'ar') == 'ar';
    switch (errorType) {
      case ApiErrorType.network:
        return ar
            ? 'مش قادرين نوصل للسيرفر، اتأكدي من الإنترنت'
            : "Can't reach the server, check your internet";
      case ApiErrorType.timeout:
        return ar
            ? 'السيرفر اتأخر في الرد، حاولي تاني'
            : 'The server took too long, please try again';
      case ApiErrorType.unauthorized:
        return ar
            ? 'انتهت الجلسة، سجّلي دخول تاني'
            : 'Your session ended, please log in again';
      case ApiErrorType.server:
        return message ??
            (ar
                ? 'حصلت مشكلة في السيرفر، حاولي تاني'
                : 'Server error, please try again');
      case ApiErrorType.rejected:
        return message;
      case null:
        return null;
    }
  }

  /// نفس الشكل القديم اللي الشاشات متعودة عليه + errorType
  Map<String, dynamic> toMap() => ok
      ? {'success': true, 'data': data}
      : {
          'success': false,
          'error': userMessage,
          'errorType': errorType!.name,
          'code': code ?? errorType!.name,
          'data': data,
        };
}

/// المكان الوحيد اللي التطبيق بيكلم منه السيرفر.
///
/// - بيحط الـ token واللغة على كل طلب (MOD: مفيش تكرار).
/// - timeout لكل طلب (PERF: Bound execution times).
/// - أي 401 → بيمسح الـ token ويرجّع Login (SEC: Revoke access).
/// - بيقبل http.Client من برّا، فالتست يقدر يبعت fake (TST).
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  /// النسخة اللي التطبيق كله بيستخدمها. التست يقدر يبدلها:
  ///   ApiClient.instance = ApiClient(httpClient: MockClient(...));
  static ApiClient instance = ApiClient();

  static const tokenKey = 'access_token';

  /// بيتحدد في main.dart: يرجّع المستخدمة لشاشة Login
  static VoidCallback? onUnauthorized;

  /// بيتحدد في main.dart: لغة التطبيق الحالية (ar / en)
  static String Function()? currentLanguage;

  // ---------------- token ----------------

  Future<String?> get token async =>
      (await SharedPreferences.getInstance()).getString(tokenKey);

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  // ---------------- requests ----------------

  Future<ApiResponse> get(String url, {bool auth = true, Duration? timeout}) =>
      _send('GET', url, auth: auth, timeout: timeout);

  Future<ApiResponse> post(
    String url, {
    Object? body,
    bool auth = true,
    Duration? timeout,
  }) => _send('POST', url, body: body, auth: auth, timeout: timeout);

  Future<ApiResponse> put(String url, {Object? body, bool auth = true}) =>
      _send('PUT', url, body: body, auth: auth);

  Future<ApiResponse> patch(String url, {Object? body, bool auth = true}) =>
      _send('PATCH', url, body: body, auth: auth);

  Future<ApiResponse> delete(String url, {Object? body, bool auth = true}) =>
      _send('DELETE', url, body: body, auth: auth);

  /// ملف (صورة) بالتوكن. null لو فشل.
  /// الـ endpoint بيرجّع الصورة نفسها مش JSON (مثلاً GET /upload/<id>).
  Future<Uint8List?> getBytes(String url, {Duration? timeout}) async {
    final watch = Stopwatch()..start();
    try {
      final response = await _http
          .get(Uri.parse(url), headers: await _headers(auth: true, json: false))
          .timeout(timeout ?? AppConfig.requestTimeout);
      _log(
        'GET $url → ${response.statusCode} (${watch.elapsedMilliseconds}ms)',
      );
      if (response.statusCode == 401) {
        await clearToken();
        onUnauthorized?.call();
        return null;
      }
      return response.statusCode == 200 ? response.bodyBytes : null;
    } catch (e) {
      _log('GET $url → FAILED after ${watch.elapsedMilliseconds}ms: $e');
      return null;
    }
  }

  /// رفع ملف (صورة) كـ multipart
  Future<ApiResponse> upload(
    String url, {
    required String field,
    required String filePath,
    Duration? timeout,
  }) async {
    final watch = Stopwatch()..start();
    try {
      final request = http.MultipartRequest('POST', Uri.parse(url))
        ..headers.addAll(await _headers(auth: true, json: false))
        ..files.add(await http.MultipartFile.fromPath(field, filePath));
      final streamed = await _http
          .send(request)
          .timeout(timeout ?? AppConfig.analyzeTimeout);
      final response = await http.Response.fromStream(streamed);
      return _handle(response, auth: true, watch: watch, label: 'POST $url');
    } catch (e) {
      return _failure(e, watch: watch, label: 'POST $url');
    }
  }

  // ---------------- internals ----------------

  Future<Map<String, String>> _headers({
    required bool auth,
    bool json = true,
  }) async {
    final t = auth ? await token : null;
    return {
      if (json) 'Content-Type': 'application/json',
      'Accept-Language': currentLanguage?.call() ?? 'ar',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  Future<ApiResponse> _send(
    String method,
    String url, {
    Object? body,
    bool auth = true,
    Duration? timeout,
  }) async {
    final watch = Stopwatch()..start();
    try {
      final request = http.Request(method, Uri.parse(url))
        ..headers.addAll(await _headers(auth: auth));
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _http
          .send(request)
          .timeout(timeout ?? AppConfig.requestTimeout);
      final response = await http.Response.fromStream(streamed);
      return _handle(response, auth: auth, watch: watch, label: '$method $url');
    } catch (e) {
      return _failure(e, watch: watch, label: '$method $url');
    }
  }

  Future<ApiResponse> _handle(
    http.Response response, {
    required bool auth,
    required Stopwatch watch,
    required String label,
  }) async {
    final code = response.statusCode;
    _log('$label → $code (${watch.elapsedMilliseconds}ms)');

    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      data = null; // مثلًا صفحة HTML من سيرفر واقع
    }

    if (code >= 200 && code < 300) {
      return ApiResponse(statusCode: code, data: data);
    }

    final message = data is Map
        ? (data['detail'] ?? data['error'] ?? data['message'])?.toString()
        : null;

    if (code == 401 && auth) {
      await clearToken();
      onUnauthorized?.call();
      return ApiResponse(
        statusCode: code,
        data: data,
        errorType: ApiErrorType.unauthorized,
        message: message,
      );
    }

    return ApiResponse(
      statusCode: code,
      data: data,
      errorType: code >= 500 ? ApiErrorType.server : ApiErrorType.rejected,
      message: message,
    );
  }

  ApiResponse _failure(
    Object e, {
    required Stopwatch watch,
    required String label,
  }) {
    _log('$label → FAILED after ${watch.elapsedMilliseconds}ms: $e');
    final type = e is TimeoutException
        ? ApiErrorType.timeout
        : (e is SocketException || e is http.ClientException)
        ? ApiErrorType.network
        : ApiErrorType.server;
    return ApiResponse(statusCode: 0, errorType: type, message: e.toString());
  }

  /// بيطبع في وضع التطوير بس، ومش بيطبع الـ body (فيه بيانات شخصية) (SEC)
  void _log(String msg) {
    if (kDebugMode) debugPrint('[API] $msg');
  }
}
